package org.jboss.netty.handler.codec.oneone;

import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelDownstreamHandler;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;

/* JADX INFO: loaded from: classes7.dex */
public abstract class OneToOneEncoder implements ChannelDownstreamHandler {
    protected abstract Object encode(ChannelHandlerContext channelHandlerContext, Channel channel, Object obj) throws Exception;

    protected OneToOneEncoder() {
    }

    @Override // org.jboss.netty.channel.ChannelDownstreamHandler
    public void handleDownstream(ChannelHandlerContext channelHandlerContext, ChannelEvent channelEvent) throws Exception {
        if (!(channelEvent instanceof MessageEvent)) {
            channelHandlerContext.sendDownstream(channelEvent);
            return;
        }
        MessageEvent messageEvent = (MessageEvent) channelEvent;
        Object message = messageEvent.getMessage();
        Object objEncode = encode(channelHandlerContext, messageEvent.getChannel(), message);
        if (message == objEncode) {
            channelHandlerContext.sendDownstream(channelEvent);
        } else if (objEncode != null) {
            Channels.write(channelHandlerContext, messageEvent.getFuture(), objEncode, messageEvent.getRemoteAddress());
        }
    }
}
