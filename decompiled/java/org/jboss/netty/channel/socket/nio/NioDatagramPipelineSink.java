package org.jboss.netty.channel.socket.nio;

import java.net.InetSocketAddress;
import java.net.SocketAddress;
import java.util.concurrent.Executor;
import java.util.concurrent.atomic.AtomicInteger;
import org.jboss.netty.channel.AbstractChannelSink;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.ChannelFutureListener;
import org.jboss.netty.channel.ChannelPipeline;
import org.jboss.netty.channel.ChannelState;
import org.jboss.netty.channel.ChannelStateEvent;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;

/* JADX INFO: loaded from: classes7.dex */
class NioDatagramPipelineSink extends AbstractChannelSink {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final AtomicInteger nextId = new AtomicInteger();
    private final int id = nextId.incrementAndGet();
    private final AtomicInteger workerIndex = new AtomicInteger();
    private final NioDatagramWorker[] workers;

    NioDatagramPipelineSink(Executor executor, int i) {
        this.workers = new NioDatagramWorker[i];
        int i2 = 0;
        while (true) {
            NioDatagramWorker[] nioDatagramWorkerArr = this.workers;
            if (i2 >= nioDatagramWorkerArr.length) {
                return;
            }
            int i3 = i2 + 1;
            nioDatagramWorkerArr[i2] = new NioDatagramWorker(this.id, i3, executor);
            i2 = i3;
        }
    }

    @Override // org.jboss.netty.channel.ChannelSink
    public void eventSunk(ChannelPipeline channelPipeline, ChannelEvent channelEvent) throws Exception {
        NioDatagramChannel nioDatagramChannel = (NioDatagramChannel) channelEvent.getChannel();
        ChannelFuture future = channelEvent.getFuture();
        if (channelEvent instanceof ChannelStateEvent) {
            ChannelStateEvent channelStateEvent = (ChannelStateEvent) channelEvent;
            ChannelState state = channelStateEvent.getState();
            Object value = channelStateEvent.getValue();
            int i = AnonymousClass1.$SwitchMap$org$jboss$netty$channel$ChannelState[state.ordinal()];
            if (i == 1) {
                if (Boolean.FALSE.equals(value)) {
                    nioDatagramChannel.worker.close(nioDatagramChannel, future);
                    return;
                }
                return;
            }
            if (i == 2) {
                if (value != null) {
                    bind(nioDatagramChannel, future, (InetSocketAddress) value);
                    return;
                } else {
                    nioDatagramChannel.worker.close(nioDatagramChannel, future);
                    return;
                }
            }
            if (i != 3) {
                if (i != 4) {
                    return;
                }
                nioDatagramChannel.worker.setInterestOps(nioDatagramChannel, future, ((Integer) value).intValue());
                return;
            } else if (value != null) {
                connect(nioDatagramChannel, future, (InetSocketAddress) value);
                return;
            } else {
                NioDatagramWorker.disconnect(nioDatagramChannel, future);
                return;
            }
        }
        if (channelEvent instanceof MessageEvent) {
            nioDatagramChannel.writeBufferQueue.offer((MessageEvent) channelEvent);
            nioDatagramChannel.worker.writeFromUserCode(nioDatagramChannel);
        }
    }

    /* JADX INFO: renamed from: org.jboss.netty.channel.socket.nio.NioDatagramPipelineSink$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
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

    private void close(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture) {
        try {
            nioDatagramChannel.getDatagramChannel().socket().close();
            if (nioDatagramChannel.setClosed()) {
                channelFuture.setSuccess();
                if (nioDatagramChannel.isBound()) {
                    Channels.fireChannelUnbound(nioDatagramChannel);
                }
                Channels.fireChannelClosed(nioDatagramChannel);
                return;
            }
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(nioDatagramChannel, th);
        }
    }

    private void bind(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture, InetSocketAddress inetSocketAddress) {
        boolean z = false;
        try {
            nioDatagramChannel.getDatagramChannel().socket().bind(inetSocketAddress);
            z = true;
            channelFuture.setSuccess();
            Channels.fireChannelBound(nioDatagramChannel, inetSocketAddress);
            nioDatagramChannel.worker.register(nioDatagramChannel, null);
        } catch (Throwable th) {
            try {
                channelFuture.setFailure(th);
                Channels.fireExceptionCaught(nioDatagramChannel, th);
            } finally {
                if (z) {
                    close(nioDatagramChannel, channelFuture);
                }
            }
        }
    }

    private void connect(NioDatagramChannel nioDatagramChannel, ChannelFuture channelFuture, SocketAddress socketAddress) {
        boolean zIsBound = nioDatagramChannel.isBound();
        channelFuture.addListener(ChannelFutureListener.CLOSE_ON_FAILURE);
        nioDatagramChannel.remoteAddress = null;
        boolean z = false;
        try {
            nioDatagramChannel.getDatagramChannel().connect(socketAddress);
            z = true;
            channelFuture.setSuccess();
            if (!zIsBound) {
                Channels.fireChannelBound(nioDatagramChannel, nioDatagramChannel.getLocalAddress());
            }
            Channels.fireChannelConnected(nioDatagramChannel, nioDatagramChannel.getRemoteAddress());
            if (zIsBound) {
                return;
            }
            nioDatagramChannel.worker.register(nioDatagramChannel, channelFuture);
        } catch (Throwable th) {
            try {
                channelFuture.setFailure(th);
                Channels.fireExceptionCaught(nioDatagramChannel, th);
            } finally {
                if (z) {
                    nioDatagramChannel.worker.close(nioDatagramChannel, channelFuture);
                }
            }
        }
    }

    NioDatagramWorker nextWorker() {
        return this.workers[Math.abs(this.workerIndex.getAndIncrement() % this.workers.length)];
    }
}
