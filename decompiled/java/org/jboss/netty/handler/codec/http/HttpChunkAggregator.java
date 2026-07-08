package org.jboss.netty.handler.codec.http;

import java.util.List;
import java.util.Map;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.SimpleChannelUpstreamHandler;
import org.jboss.netty.handler.codec.frame.TooLongFrameException;

/* JADX INFO: loaded from: classes7.dex */
public class HttpChunkAggregator extends SimpleChannelUpstreamHandler {
    private HttpMessage currentMessage;
    private final int maxContentLength;

    public HttpChunkAggregator(int i) {
        if (i <= 0) {
            throw new IllegalArgumentException("maxContentLength must be a positive integer: " + i);
        }
        this.maxContentLength = i;
    }

    @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
    public void messageReceived(ChannelHandlerContext channelHandlerContext, MessageEvent messageEvent) throws Exception {
        Object message = messageEvent.getMessage();
        HttpMessage httpMessage = this.currentMessage;
        if (message instanceof HttpMessage) {
            HttpMessage httpMessage2 = (HttpMessage) message;
            if (httpMessage2.isChunked()) {
                List<String> headers = httpMessage2.getHeaders("Transfer-Encoding");
                headers.remove("chunked");
                if (headers.isEmpty()) {
                    httpMessage2.removeHeader("Transfer-Encoding");
                }
                httpMessage2.setChunked(false);
                httpMessage2.setContent(ChannelBuffers.dynamicBuffer(messageEvent.getChannel().getConfig().getBufferFactory()));
                this.currentMessage = httpMessage2;
                return;
            }
            this.currentMessage = null;
            channelHandlerContext.sendUpstream(messageEvent);
            return;
        }
        if (!(message instanceof HttpChunk)) {
            channelHandlerContext.sendUpstream(messageEvent);
            return;
        }
        if (httpMessage == null) {
            throw new IllegalStateException("received HttpChunk without HttpMessage");
        }
        HttpChunk httpChunk = (HttpChunk) message;
        ChannelBuffer content = httpMessage.getContent();
        if (content.readableBytes() > this.maxContentLength - httpChunk.getContent().readableBytes()) {
            throw new TooLongFrameException("HTTP content length exceeded " + this.maxContentLength + " bytes.");
        }
        content.writeBytes(httpChunk.getContent());
        if (httpChunk.isLast()) {
            this.currentMessage = null;
            if (httpChunk instanceof HttpChunkTrailer) {
                for (Map.Entry<String, String> entry : ((HttpChunkTrailer) httpChunk).getHeaders()) {
                    httpMessage.setHeader(entry.getKey(), entry.getValue());
                }
            }
            httpMessage.setHeader("Content-Length", String.valueOf(content.readableBytes()));
            Channels.fireMessageReceived(channelHandlerContext, httpMessage, messageEvent.getRemoteAddress());
        }
    }
}
