package org.jboss.netty.channel.local;

import java.nio.channels.ClosedChannelException;
import java.nio.channels.NotYetConnectedException;
import java.util.Queue;
import java.util.concurrent.atomic.AtomicBoolean;
import org.jboss.netty.channel.AbstractChannel;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelConfig;
import org.jboss.netty.channel.ChannelFactory;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.ChannelPipeline;
import org.jboss.netty.channel.ChannelSink;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.DefaultChannelConfig;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.util.internal.LinkedTransferQueue;
import org.jboss.netty.util.internal.ThreadLocalBoolean;

/* JADX INFO: loaded from: classes7.dex */
final class DefaultLocalChannel extends AbstractChannel implements LocalChannel {
    final AtomicBoolean bound;
    private final ChannelConfig config;
    private final ThreadLocalBoolean delivering;
    volatile LocalAddress localAddress;
    volatile DefaultLocalChannel pairedChannel;
    volatile LocalAddress remoteAddress;
    final Queue<MessageEvent> writeBuffer;

    DefaultLocalChannel(LocalServerChannel localServerChannel, ChannelFactory channelFactory, ChannelPipeline channelPipeline, ChannelSink channelSink, DefaultLocalChannel defaultLocalChannel) {
        super(localServerChannel, channelFactory, channelPipeline, channelSink);
        this.delivering = new ThreadLocalBoolean();
        this.bound = new AtomicBoolean();
        this.writeBuffer = new LinkedTransferQueue();
        this.pairedChannel = defaultLocalChannel;
        this.config = new DefaultChannelConfig();
        Channels.fireChannelOpen(this);
    }

    @Override // org.jboss.netty.channel.Channel
    public ChannelConfig getConfig() {
        return this.config;
    }

    @Override // org.jboss.netty.channel.Channel
    public boolean isBound() {
        return this.bound.get() && isOpen();
    }

    @Override // org.jboss.netty.channel.Channel
    public boolean isConnected() {
        return this.pairedChannel != null && isOpen();
    }

    @Override // org.jboss.netty.channel.Channel
    public LocalAddress getLocalAddress() {
        return this.localAddress;
    }

    @Override // org.jboss.netty.channel.Channel
    public LocalAddress getRemoteAddress() {
        return this.remoteAddress;
    }

    void closeNow(ChannelFuture channelFuture) {
        Channel parent;
        LocalAddress localAddress = this.localAddress;
        try {
            if (!setClosed()) {
                if (localAddress != null) {
                    if (parent == null) {
                        return;
                    } else {
                        return;
                    }
                }
                return;
            }
            DefaultLocalChannel defaultLocalChannel = this.pairedChannel;
            if (defaultLocalChannel != null) {
                this.pairedChannel = null;
                Channels.fireChannelDisconnected(this);
                Channels.fireChannelUnbound(this);
            }
            Channels.fireChannelClosed(this);
            if (defaultLocalChannel != null && defaultLocalChannel.setClosed()) {
                if (defaultLocalChannel.pairedChannel != null) {
                    defaultLocalChannel.pairedChannel = null;
                    Channels.fireChannelDisconnected(defaultLocalChannel);
                    Channels.fireChannelUnbound(defaultLocalChannel);
                }
                Channels.fireChannelClosed(defaultLocalChannel);
                channelFuture.setSuccess();
                if (localAddress == null || getParent() != null) {
                    return;
                }
                LocalChannelRegistry.unregister(localAddress);
                return;
            }
            channelFuture.setSuccess();
            if (localAddress == null || getParent() != null) {
                return;
            }
            LocalChannelRegistry.unregister(localAddress);
        } finally {
            channelFuture.setSuccess();
            if (localAddress != null && getParent() == null) {
                LocalChannelRegistry.unregister(localAddress);
            }
        }
    }

    void flushWriteBuffer() {
        Throwable closedChannelException;
        DefaultLocalChannel defaultLocalChannel = this.pairedChannel;
        if (defaultLocalChannel != null) {
            if (!defaultLocalChannel.isConnected() || this.delivering.get().booleanValue()) {
                return;
            }
            this.delivering.set(true);
            while (true) {
                try {
                    MessageEvent messageEventPoll = this.writeBuffer.poll();
                    if (messageEventPoll == null) {
                        return;
                    }
                    messageEventPoll.getFuture().setSuccess();
                    Channels.fireMessageReceived(defaultLocalChannel, messageEventPoll.getMessage());
                    Channels.fireWriteComplete(this, 1L);
                } finally {
                    this.delivering.set(false);
                }
            }
        } else {
            if (isOpen()) {
                closedChannelException = new NotYetConnectedException();
            } else {
                closedChannelException = new ClosedChannelException();
            }
            while (true) {
                MessageEvent messageEventPoll2 = this.writeBuffer.poll();
                if (messageEventPoll2 == null) {
                    return;
                }
                messageEventPoll2.getFuture().setFailure(closedChannelException);
                Channels.fireExceptionCaught(this, closedChannelException);
            }
        }
    }
}
