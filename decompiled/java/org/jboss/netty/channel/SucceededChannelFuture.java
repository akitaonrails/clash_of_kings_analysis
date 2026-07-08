package org.jboss.netty.channel;

/* JADX INFO: loaded from: classes7.dex */
public class SucceededChannelFuture extends CompleteChannelFuture {
    @Override // org.jboss.netty.channel.ChannelFuture
    public Throwable getCause() {
        return null;
    }

    @Override // org.jboss.netty.channel.ChannelFuture
    public boolean isSuccess() {
        return true;
    }

    public SucceededChannelFuture(Channel channel) {
        super(channel);
    }
}
