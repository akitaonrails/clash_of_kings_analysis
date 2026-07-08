package org.jboss.netty.channel.socket.nio;

import java.io.IOException;
import java.net.ConnectException;
import java.net.SocketAddress;
import java.nio.channels.ClosedChannelException;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.util.Iterator;
import java.util.Queue;
import java.util.Set;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import org.jboss.netty.channel.AbstractChannelSink;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelException;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.ChannelFutureListener;
import org.jboss.netty.channel.ChannelPipeline;
import org.jboss.netty.channel.ChannelState;
import org.jboss.netty.channel.ChannelStateEvent;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.ThreadRenamingRunnable;
import org.jboss.netty.util.internal.IoWorkerRunnable;
import org.jboss.netty.util.internal.LinkedTransferQueue;

/* JADX INFO: loaded from: classes7.dex */
class NioClientSocketPipelineSink extends AbstractChannelSink {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) NioClientSocketPipelineSink.class);
    private static final AtomicInteger nextId = new AtomicInteger();
    final Executor bossExecutor;
    private final NioWorker[] workers;
    final int id = nextId.incrementAndGet();
    private final Boss boss = new Boss();
    private final AtomicInteger workerIndex = new AtomicInteger();

    NioClientSocketPipelineSink(Executor executor, Executor executor2, int i) {
        this.bossExecutor = executor;
        this.workers = new NioWorker[i];
        int i2 = 0;
        while (true) {
            NioWorker[] nioWorkerArr = this.workers;
            if (i2 >= nioWorkerArr.length) {
                return;
            }
            int i3 = i2 + 1;
            nioWorkerArr[i2] = new NioWorker(this.id, i3, executor2);
            i2 = i3;
        }
    }

    @Override // org.jboss.netty.channel.ChannelSink
    public void eventSunk(ChannelPipeline channelPipeline, ChannelEvent channelEvent) throws Exception {
        if (channelEvent instanceof ChannelStateEvent) {
            ChannelStateEvent channelStateEvent = (ChannelStateEvent) channelEvent;
            NioClientSocketChannel nioClientSocketChannel = (NioClientSocketChannel) channelStateEvent.getChannel();
            ChannelFuture future = channelStateEvent.getFuture();
            ChannelState state = channelStateEvent.getState();
            Object value = channelStateEvent.getValue();
            int i = AnonymousClass2.$SwitchMap$org$jboss$netty$channel$ChannelState[state.ordinal()];
            if (i == 1) {
                if (Boolean.FALSE.equals(value)) {
                    nioClientSocketChannel.worker.close(nioClientSocketChannel, future);
                    return;
                }
                return;
            }
            if (i == 2) {
                if (value != null) {
                    bind(nioClientSocketChannel, future, (SocketAddress) value);
                    return;
                } else {
                    nioClientSocketChannel.worker.close(nioClientSocketChannel, future);
                    return;
                }
            }
            if (i != 3) {
                if (i != 4) {
                    return;
                }
                nioClientSocketChannel.worker.setInterestOps(nioClientSocketChannel, future, ((Integer) value).intValue());
                return;
            } else if (value != null) {
                connect(nioClientSocketChannel, future, (SocketAddress) value);
                return;
            } else {
                nioClientSocketChannel.worker.close(nioClientSocketChannel, future);
                return;
            }
        }
        if (channelEvent instanceof MessageEvent) {
            MessageEvent messageEvent = (MessageEvent) channelEvent;
            NioSocketChannel nioSocketChannel = (NioSocketChannel) messageEvent.getChannel();
            nioSocketChannel.writeBuffer.offer(messageEvent);
            nioSocketChannel.worker.writeFromUserCode(nioSocketChannel);
        }
    }

    /* JADX INFO: renamed from: org.jboss.netty.channel.socket.nio.NioClientSocketPipelineSink$2, reason: invalid class name */
    static /* synthetic */ class AnonymousClass2 {
        static final /* synthetic */ int[] $SwitchMap$org$jboss$netty$channel$ChannelState;

        static {
            int[] iArr = new int[ChannelState.values().length];
            $SwitchMap$org$jboss$netty$channel$ChannelState = iArr;
            try {
                iArr[ChannelState.OPEN.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$org$jboss$netty$channel$ChannelState[ChannelState.BOUND.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$org$jboss$netty$channel$ChannelState[ChannelState.CONNECTED.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$org$jboss$netty$channel$ChannelState[ChannelState.INTEREST_OPS.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
        }
    }

    private void bind(NioClientSocketChannel nioClientSocketChannel, ChannelFuture channelFuture, SocketAddress socketAddress) {
        try {
            nioClientSocketChannel.socket.socket().bind(socketAddress);
            nioClientSocketChannel.boundManually = true;
            nioClientSocketChannel.setBound();
            channelFuture.setSuccess();
            Channels.fireChannelBound(nioClientSocketChannel, nioClientSocketChannel.getLocalAddress());
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioClientSocketChannel, th);
        }
    }

    private void connect(NioClientSocketChannel nioClientSocketChannel, final ChannelFuture channelFuture, SocketAddress socketAddress) {
        try {
            if (nioClientSocketChannel.socket.connect(socketAddress)) {
                nioClientSocketChannel.worker.register(nioClientSocketChannel, channelFuture);
            } else {
                nioClientSocketChannel.getCloseFuture().addListener(new ChannelFutureListener() { // from class: org.jboss.netty.channel.socket.nio.NioClientSocketPipelineSink.1
                    @Override // org.jboss.netty.channel.ChannelFutureListener
                    public void operationComplete(ChannelFuture channelFuture2) throws Exception {
                        if (channelFuture.isDone()) {
                            return;
                        }
                        channelFuture.setFailure(new ClosedChannelException());
                    }
                });
                channelFuture.addListener(ChannelFutureListener.CLOSE_ON_FAILURE);
                nioClientSocketChannel.connectFuture = channelFuture;
                this.boss.register(nioClientSocketChannel);
            }
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioClientSocketChannel, th);
            nioClientSocketChannel.worker.close(nioClientSocketChannel, Channels.succeededFuture(nioClientSocketChannel));
        }
    }

    NioWorker nextWorker() {
        return this.workers[Math.abs(this.workerIndex.getAndIncrement() % this.workers.length)];
    }

    private final class Boss implements Runnable {
        static final /* synthetic */ boolean $assertionsDisabled = false;
        volatile Selector selector;
        private boolean started;
        private final AtomicBoolean wakenUp = new AtomicBoolean();
        private final Object startStopLock = new Object();
        private final Queue<Runnable> registerTaskQueue = new LinkedTransferQueue();

        Boss() {
        }

        void register(NioClientSocketChannel nioClientSocketChannel) {
            Selector selectorOpen;
            RegisterTask registerTask = new RegisterTask(this, nioClientSocketChannel);
            synchronized (this.startStopLock) {
                if (!this.started) {
                    try {
                        selectorOpen = Selector.open();
                        this.selector = selectorOpen;
                        try {
                            NioClientSocketPipelineSink.this.bossExecutor.execute(new IoWorkerRunnable(new ThreadRenamingRunnable(this, "New I/O client boss #" + NioClientSocketPipelineSink.this.id)));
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
            Selector selector = this.selector;
            long jNanoTime = System.nanoTime();
            loop0: while (true) {
                boolean z = false;
                while (true) {
                    this.wakenUp.set(false);
                    try {
                        int iSelect = selector.select(500L);
                        if (this.wakenUp.get()) {
                            selector.wakeup();
                        }
                        processRegisterTaskQueue();
                        if (iSelect > 0) {
                            processSelectedKeys(selector.selectedKeys());
                        }
                        long jNanoTime2 = System.nanoTime();
                        if (jNanoTime2 - jNanoTime >= 500000000) {
                            try {
                                processConnectTimeout(selector.keys(), jNanoTime2);
                                jNanoTime = jNanoTime2;
                            } catch (Throwable th) {
                                th = th;
                                jNanoTime = jNanoTime2;
                                NioClientSocketPipelineSink.logger.warn("Unexpected exception in the selector loop.", th);
                                try {
                                    Thread.sleep(1000L);
                                } catch (InterruptedException unused) {
                                }
                            }
                        }
                    } catch (Throwable th2) {
                        th = th2;
                    }
                    if (!selector.keys().isEmpty()) {
                        break;
                    }
                    if (!z && (!(NioClientSocketPipelineSink.this.bossExecutor instanceof ExecutorService) || !((ExecutorService) NioClientSocketPipelineSink.this.bossExecutor).isShutdown())) {
                        z = true;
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
                                        NioClientSocketPipelineSink.logger.warn("Failed to close a selector.", e);
                                        break loop0;
                                    }
                                } finally {
                                    this.selector = null;
                                }
                            }
                            try {
                            } catch (Throwable th3) {
                                th = th3;
                                z = false;
                                throw th;
                            }
                        } catch (Throwable th4) {
                            th = th4;
                            throw th;
                        }
                    }
                    break;
                }
            }
        }

        private void processRegisterTaskQueue() {
            while (true) {
                Runnable runnablePoll = this.registerTaskQueue.poll();
                if (runnablePoll == null) {
                    return;
                } else {
                    runnablePoll.run();
                }
            }
        }

        private void processSelectedKeys(Set<SelectionKey> set) {
            Iterator<SelectionKey> it = set.iterator();
            while (it.hasNext()) {
                SelectionKey next = it.next();
                it.remove();
                if (!next.isValid()) {
                    close(next);
                } else if (next.isConnectable()) {
                    connect(next);
                }
            }
        }

        private void processConnectTimeout(Set<SelectionKey> set, long j) {
            ConnectException connectException = null;
            for (SelectionKey selectionKey : set) {
                if (selectionKey.isValid()) {
                    NioClientSocketChannel nioClientSocketChannel = (NioClientSocketChannel) selectionKey.attachment();
                    if (nioClientSocketChannel.connectDeadlineNanos > 0 && j >= nioClientSocketChannel.connectDeadlineNanos) {
                        if (connectException == null) {
                            connectException = new ConnectException("connection timed out");
                        }
                        nioClientSocketChannel.connectFuture.setFailure(connectException);
                        Channels.fireExceptionCaught(nioClientSocketChannel, connectException);
                        nioClientSocketChannel.worker.close(nioClientSocketChannel, Channels.succeededFuture(nioClientSocketChannel));
                    }
                }
            }
        }

        private void connect(SelectionKey selectionKey) {
            NioClientSocketChannel nioClientSocketChannel = (NioClientSocketChannel) selectionKey.attachment();
            try {
                if (nioClientSocketChannel.socket.finishConnect()) {
                    selectionKey.cancel();
                    nioClientSocketChannel.worker.register(nioClientSocketChannel, nioClientSocketChannel.connectFuture);
                }
            } catch (Throwable th) {
                nioClientSocketChannel.connectFuture.setFailure(th);
                Channels.fireExceptionCaught(nioClientSocketChannel, th);
                nioClientSocketChannel.worker.close(nioClientSocketChannel, Channels.succeededFuture(nioClientSocketChannel));
            }
        }

        private void close(SelectionKey selectionKey) {
            NioClientSocketChannel nioClientSocketChannel = (NioClientSocketChannel) selectionKey.attachment();
            nioClientSocketChannel.worker.close(nioClientSocketChannel, Channels.succeededFuture(nioClientSocketChannel));
        }
    }

    private static final class RegisterTask implements Runnable {
        private final Boss boss;
        private final NioClientSocketChannel channel;

        RegisterTask(Boss boss, NioClientSocketChannel nioClientSocketChannel) {
            this.boss = boss;
            this.channel = nioClientSocketChannel;
        }

        @Override // java.lang.Runnable
        public void run() {
            try {
                this.channel.socket.register(this.boss.selector, 8, this.channel);
            } catch (ClosedChannelException unused) {
                NioWorker nioWorker = this.channel.worker;
                NioClientSocketChannel nioClientSocketChannel = this.channel;
                nioWorker.close(nioClientSocketChannel, Channels.succeededFuture(nioClientSocketChannel));
            }
            int connectTimeoutMillis = this.channel.getConfig().getConnectTimeoutMillis();
            if (connectTimeoutMillis > 0) {
                this.channel.connectDeadlineNanos = System.nanoTime() + (((long) connectTimeoutMillis) * 1000000);
            }
        }
    }
}
