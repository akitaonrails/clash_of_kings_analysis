package org.jboss.netty.channel.socket.nio;

import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.CancelledKeyException;
import java.nio.channels.ClosedChannelException;
import java.nio.channels.NotYetConnectedException;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.nio.channels.SocketChannel;
import java.util.Iterator;
import java.util.Queue;
import java.util.Set;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.locks.ReadWriteLock;
import java.util.concurrent.locks.ReentrantReadWriteLock;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.channel.ChannelException;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.ReceiveBufferSizePredictor;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.ThreadRenamingRunnable;
import org.jboss.netty.util.internal.IoWorkerRunnable;
import org.jboss.netty.util.internal.LinkedTransferQueue;

/* JADX INFO: loaded from: classes7.dex */
class NioWorker implements Runnable {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    static final int CLEANUP_INTERVAL = 256;
    private final int bossId;
    private volatile int cancelledKeys;
    private final Executor executor;
    private final int id;
    volatile Selector selector;
    private boolean started;
    private volatile Thread thread;
    private static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) NioWorker.class);
    private static final int CONSTRAINT_LEVEL = NioProviderMetadata.CONSTRAINT_LEVEL;
    private final AtomicBoolean wakenUp = new AtomicBoolean();
    private final ReadWriteLock selectorGuard = new ReentrantReadWriteLock();
    private final Object startStopLock = new Object();
    private final Queue<Runnable> registerTaskQueue = new LinkedTransferQueue();
    private final Queue<Runnable> writeTaskQueue = new LinkedTransferQueue();
    private final SocketReceiveBufferPool recvBufferPool = new SocketReceiveBufferPool();
    private final SocketSendBufferPool sendBufferPool = new SocketSendBufferPool();

    NioWorker(int i, int i2, Executor executor) {
        this.bossId = i;
        this.id = i2;
        this.executor = executor;
    }

    void register(NioSocketChannel nioSocketChannel, ChannelFuture channelFuture) {
        Selector selectorOpen;
        boolean z = nioSocketChannel instanceof NioClientSocketChannel;
        RegisterTask registerTask = new RegisterTask(nioSocketChannel, channelFuture, !z);
        synchronized (this.startStopLock) {
            if (!this.started) {
                try {
                    selectorOpen = Selector.open();
                    this.selector = selectorOpen;
                    StringBuilder sb = new StringBuilder();
                    sb.append(!z ? "New I/O server worker #" : "New I/O client worker #");
                    sb.append(this.bossId);
                    sb.append('-');
                    sb.append(this.id);
                    try {
                        this.executor.execute(new IoWorkerRunnable(new ThreadRenamingRunnable(this, sb.toString())));
                    } finally {
                    }
                } catch (Throwable th) {
                    throw new ChannelException("Failed to create a selector.", th);
                }
            } else {
                selectorOpen = this.selector;
            }
            this.started = true;
            this.registerTaskQueue.offer(registerTask);
        }
        if (this.wakenUp.compareAndSet(false, true)) {
            selectorOpen.wakeup();
        }
    }

    @Override // java.lang.Runnable
    public void run() {
        this.thread = Thread.currentThread();
        Selector selector = this.selector;
        loop0: while (true) {
            boolean z = false;
            while (true) {
                this.wakenUp.set(false);
                if (CONSTRAINT_LEVEL != 0) {
                    this.selectorGuard.writeLock().lock();
                    this.selectorGuard.writeLock().unlock();
                }
                try {
                    SelectorUtil.select(selector);
                    if (this.wakenUp.get()) {
                        selector.wakeup();
                    }
                    this.cancelledKeys = 0;
                    processRegisterTaskQueue();
                    processWriteTaskQueue();
                    processSelectedKeys(selector.selectedKeys());
                } catch (Throwable th) {
                    logger.warn("Unexpected exception in the selector loop.", th);
                    try {
                        Thread.sleep(1000L);
                    } catch (InterruptedException unused) {
                    }
                }
                if (!selector.keys().isEmpty()) {
                    break;
                }
                if (!z) {
                    Executor executor = this.executor;
                    if (!(executor instanceof ExecutorService) || !((ExecutorService) executor).isShutdown()) {
                        z = true;
                    }
                }
                synchronized (this.startStopLock) {
                    try {
                        if (this.registerTaskQueue.isEmpty() && selector.keys().isEmpty()) {
                            this.started = false;
                            try {
                                try {
                                    selector.close();
                                    break loop0;
                                } catch (IOException e) {
                                    logger.warn("Failed to close a selector.", e);
                                    break loop0;
                                }
                            } finally {
                                this.selector = null;
                            }
                        }
                        try {
                        } catch (Throwable th2) {
                            th = th2;
                            z = false;
                            throw th;
                        }
                    } catch (Throwable th3) {
                        th = th3;
                    }
                    throw th;
                }
                break;
            }
        }
    }

    private void processRegisterTaskQueue() throws IOException {
        while (true) {
            Runnable runnablePoll = this.registerTaskQueue.poll();
            if (runnablePoll == null) {
                return;
            }
            runnablePoll.run();
            cleanUpCancelledKeys();
        }
    }

    private void processWriteTaskQueue() throws IOException {
        while (true) {
            Runnable runnablePoll = this.writeTaskQueue.poll();
            if (runnablePoll == null) {
                return;
            }
            runnablePoll.run();
            cleanUpCancelledKeys();
        }
    }

    private void processSelectedKeys(Set<SelectionKey> set) throws IOException {
        int i;
        Iterator<SelectionKey> it = set.iterator();
        while (it.hasNext()) {
            SelectionKey next = it.next();
            it.remove();
            try {
                i = next.readyOps();
            } catch (CancelledKeyException unused) {
                close(next);
            }
            if (((i & 1) == 0 && i != 0) || read(next)) {
                if ((i & 4) != 0) {
                    writeFromSelectorLoop(next);
                }
                if (cleanUpCancelledKeys()) {
                    return;
                }
            }
        }
    }

    private boolean cleanUpCancelledKeys() throws IOException {
        if (this.cancelledKeys < 256) {
            return false;
        }
        this.cancelledKeys = 0;
        this.selector.selectNow();
        return true;
    }

    private boolean read(SelectionKey selectionKey) {
        boolean z;
        SocketChannel socketChannel = (SocketChannel) selectionKey.channel();
        NioSocketChannel nioSocketChannel = (NioSocketChannel) selectionKey.attachment();
        ReceiveBufferSizePredictor receiveBufferSizePredictor = nioSocketChannel.getConfig().getReceiveBufferSizePredictor();
        ByteBuffer byteBufferAcquire = this.recvBufferPool.acquire(receiveBufferSizePredictor.nextReceiveBufferSize());
        int i = 0;
        int i2 = 0;
        do {
            try {
                i2 = socketChannel.read(byteBufferAcquire);
                if (i2 <= 0) {
                    break;
                }
                i += i2;
            } catch (ClosedChannelException unused) {
                z = true;
            } catch (Throwable th) {
                Channels.fireExceptionCaught(nioSocketChannel, th);
                z = true;
            }
        } while (byteBufferAcquire.hasRemaining());
        z = false;
        if (i > 0) {
            byteBufferAcquire.flip();
            ChannelBuffer buffer = nioSocketChannel.getConfig().getBufferFactory().getBuffer(i);
            buffer.setBytes(0, byteBufferAcquire);
            buffer.writerIndex(i);
            this.recvBufferPool.release(byteBufferAcquire);
            receiveBufferSizePredictor.previousReceiveBufferSize(i);
            Channels.fireMessageReceived(nioSocketChannel, buffer);
        } else {
            this.recvBufferPool.release(byteBufferAcquire);
        }
        if (i2 >= 0 && !z) {
            return true;
        }
        close(nioSocketChannel, Channels.succeededFuture(nioSocketChannel));
        return false;
    }

    private void close(SelectionKey selectionKey) {
        NioSocketChannel nioSocketChannel = (NioSocketChannel) selectionKey.attachment();
        close(nioSocketChannel, Channels.succeededFuture(nioSocketChannel));
    }

    void writeFromUserCode(NioSocketChannel nioSocketChannel) {
        if (!nioSocketChannel.isConnected()) {
            cleanUpWriteBuffer(nioSocketChannel);
        } else {
            if (scheduleWriteIfNecessary(nioSocketChannel) || nioSocketChannel.writeSuspended || nioSocketChannel.inWriteNowLoop) {
                return;
            }
            write0(nioSocketChannel);
        }
    }

    void writeFromTaskLoop(NioSocketChannel nioSocketChannel) {
        if (nioSocketChannel.writeSuspended) {
            return;
        }
        write0(nioSocketChannel);
    }

    void writeFromSelectorLoop(SelectionKey selectionKey) {
        NioSocketChannel nioSocketChannel = (NioSocketChannel) selectionKey.attachment();
        nioSocketChannel.writeSuspended = false;
        write0(nioSocketChannel);
    }

    private boolean scheduleWriteIfNecessary(NioSocketChannel nioSocketChannel) {
        Selector selector;
        Thread threadCurrentThread = Thread.currentThread();
        if (threadCurrentThread == this.thread) {
            return false;
        }
        if (nioSocketChannel.writeTaskInTaskQueue.compareAndSet(false, true)) {
            this.writeTaskQueue.offer(nioSocketChannel.writeTask);
        }
        if ((!(nioSocketChannel instanceof NioAcceptedSocketChannel) || ((NioAcceptedSocketChannel) nioSocketChannel).bossThread != threadCurrentThread) && (selector = this.selector) != null && this.wakenUp.compareAndSet(false, true)) {
            selector.wakeup();
        }
        return true;
    }

    /* JADX WARN: Removed duplicated region for block: B:58:0x00d2 A[Catch: all -> 0x00de, TryCatch #7 {, blocks: (B:5:0x0016, B:6:0x001d, B:8:0x0021, B:10:0x002b, B:40:0x0099, B:41:0x009b, B:11:0x0033, B:13:0x0040, B:56:0x00c1, B:58:0x00d2, B:12:0x003e), top: B:69:0x0016 }] */
    /* JADX WARN: Removed duplicated region for block: B:81:0x00da A[SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void write0(org.jboss.netty.channel.socket.nio.NioSocketChannel r27) {
        /*
            Method dump skipped, instruction units count: 225
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.nio.NioWorker.write0(org.jboss.netty.channel.socket.nio.NioSocketChannel):void");
    }

    private void setOpWrite(NioSocketChannel nioSocketChannel) {
        int rawInterestOps;
        boolean z;
        SelectionKey selectionKeyKeyFor = nioSocketChannel.socket.keyFor(this.selector);
        if (selectionKeyKeyFor == null) {
            return;
        }
        if (!selectionKeyKeyFor.isValid()) {
            close(selectionKeyKeyFor);
            return;
        }
        synchronized (nioSocketChannel.interestOpsLock) {
            rawInterestOps = nioSocketChannel.getRawInterestOps();
            if ((rawInterestOps & 4) == 0) {
                rawInterestOps |= 4;
                selectionKeyKeyFor.interestOps(rawInterestOps);
                z = true;
            } else {
                z = false;
            }
        }
        if (z) {
            nioSocketChannel.setRawInterestOpsNow(rawInterestOps);
        }
    }

    private void clearOpWrite(NioSocketChannel nioSocketChannel) {
        int rawInterestOps;
        boolean z;
        SelectionKey selectionKeyKeyFor = nioSocketChannel.socket.keyFor(this.selector);
        if (selectionKeyKeyFor == null) {
            return;
        }
        if (!selectionKeyKeyFor.isValid()) {
            close(selectionKeyKeyFor);
            return;
        }
        synchronized (nioSocketChannel.interestOpsLock) {
            rawInterestOps = nioSocketChannel.getRawInterestOps();
            if ((rawInterestOps & 4) != 0) {
                rawInterestOps &= -5;
                selectionKeyKeyFor.interestOps(rawInterestOps);
                z = true;
            } else {
                z = false;
            }
        }
        if (z) {
            nioSocketChannel.setRawInterestOpsNow(rawInterestOps);
        }
    }

    void close(NioSocketChannel nioSocketChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = nioSocketChannel.isConnected();
        boolean zIsBound = nioSocketChannel.isBound();
        try {
            nioSocketChannel.socket.close();
            this.cancelledKeys++;
            if (nioSocketChannel.setClosed()) {
                channelFuture.setSuccess();
                if (zIsConnected) {
                    Channels.fireChannelDisconnected(nioSocketChannel);
                }
                if (zIsBound) {
                    Channels.fireChannelUnbound(nioSocketChannel);
                }
                cleanUpWriteBuffer(nioSocketChannel);
                Channels.fireChannelClosed(nioSocketChannel);
                return;
            }
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioSocketChannel, th);
        }
    }

    private void cleanUpWriteBuffer(NioSocketChannel nioSocketChannel) {
        Throwable closedChannelException;
        boolean z;
        Throwable closedChannelException2;
        synchronized (nioSocketChannel.writeLock) {
            MessageEvent messageEvent = nioSocketChannel.currentWriteEvent;
            closedChannelException = null;
            if (messageEvent != null) {
                if (nioSocketChannel.isOpen()) {
                    closedChannelException2 = new NotYetConnectedException();
                } else {
                    closedChannelException2 = new ClosedChannelException();
                }
                ChannelFuture future = messageEvent.getFuture();
                nioSocketChannel.currentWriteBuffer.release();
                nioSocketChannel.currentWriteBuffer = null;
                nioSocketChannel.currentWriteEvent = null;
                future.setFailure(closedChannelException2);
                closedChannelException = closedChannelException2;
                z = true;
            } else {
                z = false;
            }
            Queue<MessageEvent> queue = nioSocketChannel.writeBuffer;
            if (!queue.isEmpty()) {
                if (closedChannelException == null) {
                    if (nioSocketChannel.isOpen()) {
                        closedChannelException = new NotYetConnectedException();
                    } else {
                        closedChannelException = new ClosedChannelException();
                    }
                }
                while (true) {
                    MessageEvent messageEventPoll = queue.poll();
                    if (messageEventPoll == null) {
                        break;
                    }
                    messageEventPoll.getFuture().setFailure(closedChannelException);
                    z = true;
                }
            }
        }
        if (z) {
            Channels.fireExceptionCaught(nioSocketChannel, closedChannelException);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:37:0x0087  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    void setInterestOps(org.jboss.netty.channel.socket.nio.NioSocketChannel r8, org.jboss.netty.channel.ChannelFuture r9, int r10) {
        /*
            r7 = this;
            java.lang.Object r0 = r8.interestOpsLock     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
            monitor-enter(r0)     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
            java.nio.channels.Selector r1 = r7.selector     // Catch: java.lang.Throwable -> L9a
            java.nio.channels.SocketChannel r2 = r8.socket     // Catch: java.lang.Throwable -> L9a
            java.nio.channels.SelectionKey r2 = r2.keyFor(r1)     // Catch: java.lang.Throwable -> L9a
            if (r2 == 0) goto L95
            if (r1 != 0) goto L11
            goto L95
        L11:
            r10 = r10 & (-5)
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9a
            r3 = r3 & 4
            r10 = r10 | r3
            int r3 = org.jboss.netty.channel.socket.nio.NioWorker.CONSTRAINT_LEVEL     // Catch: java.lang.Throwable -> L9a
            r4 = 1
            r5 = 0
            if (r3 == 0) goto L6a
            if (r3 == r4) goto L2c
            r6 = 2
            if (r3 != r6) goto L26
            goto L2c
        L26:
            java.lang.Error r10 = new java.lang.Error     // Catch: java.lang.Throwable -> L9a
            r10.<init>()     // Catch: java.lang.Throwable -> L9a
            throw r10     // Catch: java.lang.Throwable -> L9a
        L2c:
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9a
            if (r3 == r10) goto L87
            java.lang.Thread r3 = java.lang.Thread.currentThread()     // Catch: java.lang.Throwable -> L9a
            java.lang.Thread r6 = r7.thread     // Catch: java.lang.Throwable -> L9a
            if (r3 != r6) goto L3e
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L9a
            goto L88
        L3e:
            java.util.concurrent.locks.ReadWriteLock r3 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9a
            java.util.concurrent.locks.Lock r3 = r3.readLock()     // Catch: java.lang.Throwable -> L9a
            r3.lock()     // Catch: java.lang.Throwable -> L9a
            java.util.concurrent.atomic.AtomicBoolean r3 = r7.wakenUp     // Catch: java.lang.Throwable -> L5f
            boolean r3 = r3.compareAndSet(r5, r4)     // Catch: java.lang.Throwable -> L5f
            if (r3 == 0) goto L52
            r1.wakeup()     // Catch: java.lang.Throwable -> L5f
        L52:
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L5f
            java.util.concurrent.locks.ReadWriteLock r1 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9a
            java.util.concurrent.locks.Lock r1 = r1.readLock()     // Catch: java.lang.Throwable -> L9a
            r1.unlock()     // Catch: java.lang.Throwable -> L9a
            goto L88
        L5f:
            r10 = move-exception
            java.util.concurrent.locks.ReadWriteLock r1 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9a
            java.util.concurrent.locks.Lock r1 = r1.readLock()     // Catch: java.lang.Throwable -> L9a
            r1.unlock()     // Catch: java.lang.Throwable -> L9a
            throw r10     // Catch: java.lang.Throwable -> L9a
        L6a:
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9a
            if (r3 == r10) goto L87
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L9a
            java.lang.Thread r2 = java.lang.Thread.currentThread()     // Catch: java.lang.Throwable -> L9a
            java.lang.Thread r3 = r7.thread     // Catch: java.lang.Throwable -> L9a
            if (r2 == r3) goto L88
            java.util.concurrent.atomic.AtomicBoolean r2 = r7.wakenUp     // Catch: java.lang.Throwable -> L9a
            boolean r2 = r2.compareAndSet(r5, r4)     // Catch: java.lang.Throwable -> L9a
            if (r2 == 0) goto L88
            r1.wakeup()     // Catch: java.lang.Throwable -> L9a
            goto L88
        L87:
            r4 = 0
        L88:
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9a
            r9.setSuccess()     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
            if (r4 == 0) goto Lb0
            r8.setRawInterestOpsNow(r10)     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
            org.jboss.netty.channel.Channels.fireChannelInterestChanged(r8)     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
            goto Lb0
        L95:
            r8.setRawInterestOpsNow(r10)     // Catch: java.lang.Throwable -> L9a
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9a
            return
        L9a:
            r10 = move-exception
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9a
            throw r10     // Catch: java.lang.Throwable -> L9d java.nio.channels.CancelledKeyException -> La5
        L9d:
            r10 = move-exception
            r9.setFailure(r10)
            org.jboss.netty.channel.Channels.fireExceptionCaught(r8, r10)
            goto Lb0
        La5:
            java.nio.channels.ClosedChannelException r10 = new java.nio.channels.ClosedChannelException
            r10.<init>()
            r9.setFailure(r10)
            org.jboss.netty.channel.Channels.fireExceptionCaught(r8, r10)
        Lb0:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.nio.NioWorker.setInterestOps(org.jboss.netty.channel.socket.nio.NioSocketChannel, org.jboss.netty.channel.ChannelFuture, int):void");
    }

    private final class RegisterTask implements Runnable {
        private final NioSocketChannel channel;
        private final ChannelFuture future;
        private final boolean server;

        RegisterTask(NioSocketChannel nioSocketChannel, ChannelFuture channelFuture, boolean z) {
            this.channel = nioSocketChannel;
            this.future = channelFuture;
            this.server = z;
        }

        @Override // java.lang.Runnable
        public void run() {
            InetSocketAddress localAddress = this.channel.getLocalAddress();
            InetSocketAddress remoteAddress = this.channel.getRemoteAddress();
            if (localAddress == null || remoteAddress == null) {
                ChannelFuture channelFuture = this.future;
                if (channelFuture != null) {
                    channelFuture.setFailure(new ClosedChannelException());
                }
                NioWorker nioWorker = NioWorker.this;
                NioSocketChannel nioSocketChannel = this.channel;
                nioWorker.close(nioSocketChannel, Channels.succeededFuture(nioSocketChannel));
                return;
            }
            try {
                if (this.server) {
                    this.channel.socket.configureBlocking(false);
                }
                synchronized (this.channel.interestOpsLock) {
                    this.channel.socket.register(NioWorker.this.selector, this.channel.getRawInterestOps(), this.channel);
                }
                if (this.future != null) {
                    this.channel.setConnected();
                    this.future.setSuccess();
                }
            } catch (IOException e) {
                ChannelFuture channelFuture2 = this.future;
                if (channelFuture2 != null) {
                    channelFuture2.setFailure(e);
                }
                NioWorker nioWorker2 = NioWorker.this;
                NioSocketChannel nioSocketChannel2 = this.channel;
                nioWorker2.close(nioSocketChannel2, Channels.succeededFuture(nioSocketChannel2));
                if (!(e instanceof ClosedChannelException)) {
                    throw new ChannelException("Failed to register a socket to the selector.", e);
                }
            }
            if (this.server) {
                return;
            }
            if (!((NioClientSocketChannel) this.channel).boundManually) {
                Channels.fireChannelBound(this.channel, localAddress);
            }
            Channels.fireChannelConnected(this.channel, remoteAddress);
        }
    }
}
