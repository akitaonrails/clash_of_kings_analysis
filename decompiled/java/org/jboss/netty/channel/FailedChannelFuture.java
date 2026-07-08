package org.jboss.netty.channel;

/* JADX INFO: loaded from: classes7.dex */
public class FailedChannelFuture extends CompleteChannelFuture {
    private final Throwable cause;

    @Override // org.jboss.netty.channel.ChannelFuture
    public boolean isSuccess() {
        return false;
    }

    public FailedChannelFuture(Channel channel, Throwable th) {
        super(channel);
        if (th == null) {
            throw new NullPointerException("cause");
        }
        this.cause = th;
    }

    @Override // org.jboss.netty.channel.ChannelFuture
    public Throwable getCause() {
        return this.cause;
    }
}
