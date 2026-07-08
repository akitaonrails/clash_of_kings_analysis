package org.jboss.netty.channel.socket.nio;

import java.io.IOException;
import java.net.SocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.CancelledKeyException;
import java.nio.channels.ClosedChannelException;
import java.nio.channels.DatagramChannel;
import java.nio.channels.NotYetConnectedException;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.util.Iterator;
import java.util.Queue;
import java.util.Set;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.locks.ReadWriteLock;
import java.util.concurrent.locks.ReentrantReadWriteLock;
import org.jboss.netty.buffer.ChannelBufferFactory;
import org.jboss.netty.channel.ChannelException;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.ReceiveBufferSizePredictor;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.ThreadRenamingRunnable;
import org.jboss.netty.util.internal.LinkedTransferQueue;

/* JADX INFO: loaded from: classes7.dex */
class NioDatagramWorker implements Runnable {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) NioDatagramWorker.class);
    private final int bossId;
    private volatile int cancelledKeys;
    private final Executor executor;
    private final int id;
    volatile Selector selector;
    private boolean started;
    private volatile Thread thread;
    private final AtomicBoolean wakenUp = new AtomicBoolean();
    private final ReadWriteLock selectorGuard = new ReentrantReadWriteLock();
    private final Object startStopLock = new Object();
    private final Queue<Runnable> registerTaskQueue = new LinkedTransferQueue();
    private final Queue<Runnable> writeTaskQueue = new LinkedTransferQueue();
    private final SocketSendBufferPool sendBufferPool = new SocketSendBufferPool();

    NioDatagramWorker(int i, int i2, Executor executor) {
        this.bossId = i;
        this.id = i2;
        this.executor = executor;
    }

    void register(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture) {
        Selector selectorOpen;
        ChannelRegistionTask channelRegistionTask = new ChannelRegistionTask(nioDatagramChannel, channelFuture);
        synchronized (this.startStopLock) {
            if (!this.started) {
                try {
                    selectorOpen = Selector.open();
                    this.selector = selectorOpen;
                    try {
                        this.executor.execute(new ThreadRenamingRunnable(this, "New I/O datagram worker #" + this.bossId + "'-'" + this.id));
                    } finally {
                    }
                } catch (Throwable th) {
                    throw new ChannelException("Failed to create a selector.", th);
                }
            } else {
                selectorOpen = this.selector;
            }
            this.started = true;
            this.registerTaskQueue.offer(channelRegistionTask);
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
                if (NioProviderMetadata.CONSTRAINT_LEVEL != 0) {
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
        SocketAddress socketAddressReceive;
        boolean z;
        NioDatagramChannel nioDatagramChannel = (NioDatagramChannel) selectionKey.attachment();
        ReceiveBufferSizePredictor receiveBufferSizePredictor = nioDatagramChannel.getConfig().getReceiveBufferSizePredictor();
        ChannelBufferFactory bufferFactory = nioDatagramChannel.getConfig().getBufferFactory();
        DatagramChannel datagramChannel = (DatagramChannel) selectionKey.channel();
        ByteBuffer byteBufferOrder = ByteBuffer.allocate(receiveBufferSizePredictor.nextReceiveBufferSize()).order(bufferFactory.getDefaultOrder());
        try {
            socketAddressReceive = datagramChannel.receive(byteBufferOrder);
            z = false;
        } catch (ClosedChannelException unused) {
            socketAddressReceive = null;
            z = true;
        } catch (Throwable th) {
            Channels.fireExceptionCaught(nioDatagramChannel, th);
            socketAddressReceive = null;
            z = true;
        }
        if (socketAddressReceive != null) {
            byteBufferOrder.flip();
            int iRemaining = byteBufferOrder.remaining();
            if (iRemaining > 0) {
                receiveBufferSizePredictor.previousReceiveBufferSize(iRemaining);
                Channels.fireMessageReceived(nioDatagramChannel, bufferFactory.getBuffer(byteBufferOrder), socketAddressReceive);
            }
        }
        if (!z) {
            return true;
        }
        close(nioDatagramChannel, Channels.succeededFuture(nioDatagramChannel));
        return false;
    }

    private void close(SelectionKey selectionKey) {
        NioDatagramChannel nioDatagramChannel = (NioDatagramChannel) selectionKey.attachment();
        close(nioDatagramChannel, Channels.succeededFuture(nioDatagramChannel));
    }

    void writeFromUserCode(NioDatagramChannel nioDatagramChannel) {
        if (!nioDatagramChannel.isOpen()) {
            cleanUpWriteBuffer(nioDatagramChannel);
        } else {
            if (scheduleWriteIfNecessary(nioDatagramChannel) || nioDatagramChannel.writeSuspended || nioDatagramChannel.inWriteNowLoop) {
                return;
            }
            write0(nioDatagramChannel);
        }
    }

    void writeFromTaskLoop(NioDatagramChannel nioDatagramChannel) {
        if (nioDatagramChannel.writeSuspended) {
            return;
        }
        write0(nioDatagramChannel);
    }

    void writeFromSelectorLoop(SelectionKey selectionKey) {
        NioDatagramChannel nioDatagramChannel = (NioDatagramChannel) selectionKey.attachment();
        nioDatagramChannel.writeSuspended = false;
        write0(nioDatagramChannel);
    }

    private boolean scheduleWriteIfNecessary(NioDatagramChannel nioDatagramChannel) {
        Thread thread = this.thread;
        if (thread != null && Thread.currentThread() == thread) {
            return false;
        }
        if (nioDatagramChannel.writeTaskInTaskQueue.compareAndSet(false, true)) {
            this.writeTaskQueue.offer(nioDatagramChannel.writeTask);
        }
        Selector selector = this.selector;
        if (selector != null && this.wakenUp.compareAndSet(false, true)) {
            selector.wakeup();
        }
        return true;
    }

    /* JADX WARN: Removed duplicated region for block: B:53:0x00a9  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void write0(org.jboss.netty.channel.socket.nio.NioDatagramChannel r22) {
        /*
            Method dump skipped, instruction units count: 224
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.nio.NioDatagramWorker.write0(org.jboss.netty.channel.socket.nio.NioDatagramChannel):void");
    }

    private void setOpWrite(NioDatagramChannel nioDatagramChannel) {
        int rawInterestOps;
        boolean z;
        SelectionKey selectionKeyKeyFor = nioDatagramChannel.getDatagramChannel().keyFor(this.selector);
        if (selectionKeyKeyFor == null) {
            return;
        }
        if (!selectionKeyKeyFor.isValid()) {
            close(selectionKeyKeyFor);
            return;
        }
        synchronized (nioDatagramChannel.interestOpsLock) {
            rawInterestOps = nioDatagramChannel.getRawInterestOps();
            if ((rawInterestOps & 4) == 0) {
                rawInterestOps |= 4;
                selectionKeyKeyFor.interestOps(rawInterestOps);
                z = true;
            } else {
                z = false;
            }
        }
        if (z) {
            nioDatagramChannel.setRawInterestOpsNow(rawInterestOps);
        }
    }

    private void clearOpWrite(NioDatagramChannel nioDatagramChannel) {
        int rawInterestOps;
        boolean z;
        SelectionKey selectionKeyKeyFor = nioDatagramChannel.getDatagramChannel().keyFor(this.selector);
        if (selectionKeyKeyFor == null) {
            return;
        }
        if (!selectionKeyKeyFor.isValid()) {
            close(selectionKeyKeyFor);
            return;
        }
        synchronized (nioDatagramChannel.interestOpsLock) {
            rawInterestOps = nioDatagramChannel.getRawInterestOps();
            if ((rawInterestOps & 4) != 0) {
                rawInterestOps &= -5;
                selectionKeyKeyFor.interestOps(rawInterestOps);
                z = true;
            } else {
                z = false;
            }
        }
        if (z) {
            nioDatagramChannel.setRawInterestOpsNow(rawInterestOps);
        }
    }

    static void disconnect(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = nioDatagramChannel.isConnected();
        try {
            nioDatagramChannel.getDatagramChannel().disconnect();
            channelFuture.setSuccess();
            if (zIsConnected) {
                Channels.fireChannelDisconnected(nioDatagramChannel);
            }
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioDatagramChannel, th);
        }
    }

    void close(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = nioDatagramChannel.isConnected();
        boolean zIsBound = nioDatagramChannel.isBound();
        try {
            nioDatagramChannel.getDatagramChannel().close();
            this.cancelledKeys++;
            if (nioDatagramChannel.setClosed()) {
                channelFuture.setSuccess();
                if (zIsConnected) {
                    Channels.fireChannelDisconnected(nioDatagramChannel);
                }
                if (zIsBound) {
                    Channels.fireChannelUnbound(nioDatagramChannel);
                }
                cleanUpWriteBuffer(nioDatagramChannel);
                Channels.fireChannelClosed(nioDatagramChannel);
                return;
            }
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioDatagramChannel, th);
        }
    }

    private void cleanUpWriteBuffer(NioDatagramChannel nioDatagramChannel) {
        Throwable closedChannelException;
        boolean z;
        Throwable closedChannelException2;
        synchronized (nioDatagramChannel.writeLock) {
            MessageEvent messageEvent = nioDatagramChannel.currentWriteEvent;
            closedChannelException = null;
            if (messageEvent != null) {
                if (nioDatagramChannel.isOpen()) {
                    closedChannelException2 = new NotYetConnectedException();
                } else {
                    closedChannelException2 = new ClosedChannelException();
                }
                ChannelFuture future = messageEvent.getFuture();
                nioDatagramChannel.currentWriteBuffer.release();
                nioDatagramChannel.currentWriteBuffer = null;
                nioDatagramChannel.currentWriteEvent = null;
                future.setFailure(closedChannelException2);
                closedChannelException = closedChannelException2;
                z = true;
            } else {
                z = false;
            }
            Queue<MessageEvent> queue = nioDatagramChannel.writeBufferQueue;
            if (!queue.isEmpty()) {
                if (closedChannelException == null) {
                    if (nioDatagramChannel.isOpen()) {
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
            Channels.fireExceptionCaught(nioDatagramChannel, closedChannelException);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:37:0x0089  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    void setInterestOps(org.jboss.netty.channel.socket.nio.NioDatagramChannel r8, org.jboss.netty.channel.ChannelFuture r9, int r10) {
        /*
            r7 = this;
            java.lang.Object r0 = r8.interestOpsLock     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
            monitor-enter(r0)     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
            java.nio.channels.Selector r1 = r7.selector     // Catch: java.lang.Throwable -> L9c
            java.nio.channels.DatagramChannel r2 = r8.getDatagramChannel()     // Catch: java.lang.Throwable -> L9c
            java.nio.channels.SelectionKey r2 = r2.keyFor(r1)     // Catch: java.lang.Throwable -> L9c
            if (r2 == 0) goto L97
            if (r1 != 0) goto L13
            goto L97
        L13:
            r10 = r10 & (-5)
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9c
            r3 = r3 & 4
            r10 = r10 | r3
            int r3 = org.jboss.netty.channel.socket.nio.NioProviderMetadata.CONSTRAINT_LEVEL     // Catch: java.lang.Throwable -> L9c
            r4 = 1
            r5 = 0
            if (r3 == 0) goto L6c
            if (r3 == r4) goto L2e
            r6 = 2
            if (r3 != r6) goto L28
            goto L2e
        L28:
            java.lang.Error r10 = new java.lang.Error     // Catch: java.lang.Throwable -> L9c
            r10.<init>()     // Catch: java.lang.Throwable -> L9c
            throw r10     // Catch: java.lang.Throwable -> L9c
        L2e:
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9c
            if (r3 == r10) goto L89
            java.lang.Thread r3 = java.lang.Thread.currentThread()     // Catch: java.lang.Throwable -> L9c
            java.lang.Thread r6 = r7.thread     // Catch: java.lang.Throwable -> L9c
            if (r3 != r6) goto L40
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L9c
            goto L8a
        L40:
            java.util.concurrent.locks.ReadWriteLock r3 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9c
            java.util.concurrent.locks.Lock r3 = r3.readLock()     // Catch: java.lang.Throwable -> L9c
            r3.lock()     // Catch: java.lang.Throwable -> L9c
            java.util.concurrent.atomic.AtomicBoolean r3 = r7.wakenUp     // Catch: java.lang.Throwable -> L61
            boolean r3 = r3.compareAndSet(r5, r4)     // Catch: java.lang.Throwable -> L61
            if (r3 == 0) goto L54
            r1.wakeup()     // Catch: java.lang.Throwable -> L61
        L54:
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L61
            java.util.concurrent.locks.ReadWriteLock r1 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9c
            java.util.concurrent.locks.Lock r1 = r1.readLock()     // Catch: java.lang.Throwable -> L9c
            r1.unlock()     // Catch: java.lang.Throwable -> L9c
            goto L8a
        L61:
            r10 = move-exception
            java.util.concurrent.locks.ReadWriteLock r1 = r7.selectorGuard     // Catch: java.lang.Throwable -> L9c
            java.util.concurrent.locks.Lock r1 = r1.readLock()     // Catch: java.lang.Throwable -> L9c
            r1.unlock()     // Catch: java.lang.Throwable -> L9c
            throw r10     // Catch: java.lang.Throwable -> L9c
        L6c:
            int r3 = r8.getRawInterestOps()     // Catch: java.lang.Throwable -> L9c
            if (r3 == r10) goto L89
            r2.interestOps(r10)     // Catch: java.lang.Throwable -> L9c
            java.lang.Thread r2 = java.lang.Thread.currentThread()     // Catch: java.lang.Throwable -> L9c
            java.lang.Thread r3 = r7.thread     // Catch: java.lang.Throwable -> L9c
            if (r2 == r3) goto L8a
            java.util.concurrent.atomic.AtomicBoolean r2 = r7.wakenUp     // Catch: java.lang.Throwable -> L9c
            boolean r2 = r2.compareAndSet(r5, r4)     // Catch: java.lang.Throwable -> L9c
            if (r2 == 0) goto L8a
            r1.wakeup()     // Catch: java.lang.Throwable -> L9c
            goto L8a
        L89:
            r4 = 0
        L8a:
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9c
            r9.setSuccess()     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
            if (r4 == 0) goto Lb2
            r8.setRawInterestOpsNow(r10)     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
            org.jboss.netty.channel.Channels.fireChannelInterestChanged(r8)     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
            goto Lb2
        L97:
            r8.setRawInterestOpsNow(r10)     // Catch: java.lang.Throwable -> L9c
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9c
            return
        L9c:
            r10 = move-exception
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L9c
            throw r10     // Catch: java.lang.Throwable -> L9f java.nio.channels.CancelledKeyException -> La7
        L9f:
            r10 = move-exception
            r9.setFailure(r10)
            org.jboss.netty.channel.Channels.fireExceptionCaught(r8, r10)
            goto Lb2
        La7:
            java.nio.channels.ClosedChannelException r10 = new java.nio.channels.ClosedChannelException
            r10.<init>()
            r9.setFailure(r10)
            org.jboss.netty.channel.Channels.fireExceptionCaught(r8, r10)
        Lb2:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.nio.NioDatagramWorker.setInterestOps(org.jboss.netty.channel.socket.nio.NioDatagramChannel, org.jboss.netty.channel.ChannelFuture, int):void");
    }

    private final class ChannelRegistionTask implements Runnable {
        private final NioDatagramChannel channel;
        private final ChannelFuture future;

        ChannelRegistionTask(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture) {
            this.channel = nioDatagramChannel;
            this.future = channelFuture;
        }

        @Override // java.lang.Runnable
        public void run() {
            if (this.channel.getLocalAddress() == null) {
                ChannelFuture channelFuture = this.future;
                if (channelFuture != null) {
                    channelFuture.setFailure(new ClosedChannelException());
                }
                NioDatagramWorker nioDatagramWorker = NioDatagramWorker.this;
                NioDatagramChannel nioDatagramChannel = this.channel;
                nioDatagramWorker.close(nioDatagramChannel, Channels.succeededFuture(nioDatagramChannel));
                return;
            }
            try {
                synchronized (this.channel.interestOpsLock) {
                    this.channel.getDatagramChannel().register(NioDatagramWorker.this.selector, this.channel.getRawInterestOps(), this.channel);
                }
                ChannelFuture channelFuture2 = this.future;
                if (channelFuture2 != null) {
                    channelFuture2.setSuccess();
                }
            } catch (ClosedChannelException e) {
                ChannelFuture channelFuture3 = this.future;
                if (channelFuture3 != null) {
                    channelFuture3.setFailure(e);
                }
                NioDatagramWorker nioDatagramWorker2 = NioDatagramWorker.this;
                NioDatagramChannel nioDatagramChannel2 = this.channel;
                nioDatagramWorker2.close(nioDatagramChannel2, Channels.succeededFuture(nioDatagramChannel2));
                throw new ChannelException("Failed to register a socket to the selector.", e);
            }
        }
    }
}
