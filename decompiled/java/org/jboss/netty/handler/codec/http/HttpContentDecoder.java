package org.jboss.netty.handler.codec.http;

import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.SimpleChannelUpstreamHandler;
import org.jboss.netty.handler.codec.embedder.DecoderEmbedder;

/* JADX INFO: loaded from: classes7.dex */
public abstract class HttpContentDecoder extends SimpleChannelUpstreamHandler {
    private DecoderEmbedder<ChannelBuffer> decoder;

    protected abstract DecoderEmbedder<ChannelBuffer> newContentDecoder(String str) throws Exception;

    protected HttpContentDecoder() {
    }

    @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
    public void messageReceived(ChannelHandlerContext channelHandlerContext, MessageEvent messageEvent) throws Exception {
        String strTrim;
        Object message = messageEvent.getMessage();
        if (message instanceof HttpMessage) {
            HttpMessage httpMessage = (HttpMessage) message;
            this.decoder = null;
            String header = httpMessage.getHeader("Content-Encoding");
            if (header != null) {
                strTrim = header.trim();
            } else {
                strTrim = "identity";
            }
            if (httpMessage.isChunked() || httpMessage.getContent().readable()) {
                DecoderEmbedder<ChannelBuffer> decoderEmbedderNewContentDecoder = newContentDecoder(strTrim);
                this.decoder = decoderEmbedderNewContentDecoder;
                if (decoderEmbedderNewContentDecoder != null) {
                    httpMessage.setHeader("Content-Encoding", getTargetContentEncoding(strTrim));
                    if (!httpMessage.isChunked()) {
                        ChannelBuffer channelBufferWrappedBuffer = ChannelBuffers.wrappedBuffer(decode(httpMessage.getContent()), finishDecode());
                        httpMessage.setContent(channelBufferWrappedBuffer);
                        if (httpMessage.containsHeader("Content-Length")) {
                            httpMessage.setHeader("Content-Length", Integer.toString(channelBufferWrappedBuffer.readableBytes()));
                        }
                    }
                }
            }
            channelHandlerContext.sendUpstream(messageEvent);
            return;
        }
        if (message instanceof HttpChunk) {
            HttpChunk httpChunk = (HttpChunk) message;
            ChannelBuffer content = httpChunk.getContent();
            if (this.decoder != null) {
                if (!httpChunk.isLast()) {
                    ChannelBuffer channelBufferDecode = decode(content);
                    if (channelBufferDecode.readable()) {
                        httpChunk.setContent(channelBufferDecode);
                        channelHandlerContext.sendUpstream(messageEvent);
                        return;
                    }
                    return;
                }
                ChannelBuffer channelBufferFinishDecode = finishDecode();
                if (channelBufferFinishDecode.readable()) {
                    Channels.fireMessageReceived(channelHandlerContext, new DefaultHttpChunk(channelBufferFinishDecode), messageEvent.getRemoteAddress());
                }
                channelHandlerContext.sendUpstream(messageEvent);
                return;
            }
            channelHandlerContext.sendUpstream(messageEvent);
            return;
        }
        channelHandlerContext.sendUpstream(messageEvent);
    }

    protected String getTargetContentEncoding(String str) throws Exception {
        return "identity";
    }

    private ChannelBuffer decode(ChannelBuffer channelBuffer) {
        this.decoder.offer(channelBuffer);
        DecoderEmbedder<ChannelBuffer> decoderEmbedder = this.decoder;
        return ChannelBuffers.wrappedBuffer((ChannelBuffer[]) decoderEmbedder.pollAll(new ChannelBuffer[decoderEmbedder.size()]));
    }

    private ChannelBuffer finishDecode() {
        ChannelBuffer channelBufferWrappedBuffer;
        if (this.decoder.finish()) {
            DecoderEmbedder<ChannelBuffer> decoderEmbedder = this.decoder;
            channelBufferWrappedBuffer = ChannelBuffers.wrappedBuffer((ChannelBuffer[]) decoderEmbedder.pollAll(new ChannelBuffer[decoderEmbedder.size()]));
        } else {
            channelBufferWrappedBuffer = ChannelBuffers.EMPTY_BUFFER;
        }
        this.decoder = null;
        return channelBufferWrappedBuffer;
    }
}
