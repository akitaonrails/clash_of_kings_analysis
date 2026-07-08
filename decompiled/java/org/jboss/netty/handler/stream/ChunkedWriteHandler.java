package org.jboss.netty.handler.stream;

import java.util.Queue;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelDownstreamHandler;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.ChannelFutureListener;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.ChannelState;
import org.jboss.netty.channel.ChannelStateEvent;
import org.jboss.netty.channel.ChannelUpstreamHandler;
import org.jboss.netty.channel.Channels;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.internal.LinkedTransferQueue;

/* JADX INFO: loaded from: classes7.dex */
public class ChunkedWriteHandler implements ChannelUpstreamHandler, ChannelDownstreamHandler {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) ChunkedWriteHandler.class);
    private ChannelHandlerContext ctx;
    private MessageEvent currentEvent;
    private final Queue<MessageEvent> queue = new LinkedTransferQueue();

    public void resumeTransfer() {
        ChannelHandlerContext channelHandlerContext = this.ctx;
        if (channelHandlerContext == null) {
            return;
        }
        try {
            flush(channelHandlerContext);
        } catch (Exception e) {
            logger.warn("Unexpected exception while sending chunks.", e);
        }
    }

    @Override // org.jboss.netty.channel.ChannelDownstreamHandler
    public void handleDownstream(ChannelHandlerContext channelHandlerContext, ChannelEvent channelEvent) throws Exception {
        if (!(channelEvent instanceof MessageEvent)) {
            channelHandlerContext.sendDownstream(channelEvent);
            return;
        }
        this.queue.offer((MessageEvent) channelEvent);
        if (channelHandlerContext.getChannel().isWritable()) {
            this.ctx = channelHandlerContext;
            flush(channelHandlerContext);
        }
    }

    @Override // org.jboss.netty.channel.ChannelUpstreamHandler
    public void handleUpstream(ChannelHandlerContext channelHandlerContext, ChannelEvent channelEvent) throws Exception {
        if (channelEvent instanceof ChannelStateEvent) {
            ChannelStateEvent channelStateEvent = (ChannelStateEvent) channelEvent;
            int i = AnonymousClass2.$SwitchMap$org$jboss$netty$channel$ChannelState[channelStateEvent.getState().ordinal()];
            if (i == 1) {
                flush(channelHandlerContext);
            } else if (i == 2 && !Boolean.TRUE.equals(channelStateEvent.getValue())) {
                discard(channelHandlerContext);
            }
        }
        channelHandlerContext.sendUpstream(channelEvent);
    }

    /* JADX INFO: renamed from: org.jboss.netty.handler.stream.ChunkedWriteHandler$2, reason: invalid class name */
    static /* synthetic */ class AnonymousClass2 {
        static final /* synthetic */ int[] $SwitchMap$org$jboss$netty$channel$ChannelState;

        static {
            int[] iArr = new int[ChannelState.values().length];
            $SwitchMap$org$jboss$netty$channel$ChannelState = iArr;
            try {
                iArr[ChannelState.INTEREST_OPS.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$org$jboss$netty$channel$ChannelState[ChannelState.OPEN.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    private synchronized void discard(ChannelHandlerContext channelHandlerContext) {
        while (true) {
            if (this.currentEvent == null) {
                this.currentEvent = this.queue.poll();
            }
            MessageEvent messageEvent = this.currentEvent;
            if (messageEvent != null) {
                this.currentEvent = null;
                Object message = messageEvent.getMessage();
                if (message instanceof ChunkedInput) {
                    closeInput((ChunkedInput) message);
                    Channels.write(channelHandlerContext, messageEvent.getFuture(), ChannelBuffers.EMPTY_BUFFER, messageEvent.getRemoteAddress());
                } else {
                    channelHandlerContext.sendDownstream(messageEvent);
                }
            }
        }
    }

    private synchronized void flush(ChannelHandlerContext channelHandlerContext) throws Exception {
        boolean z;
        ChannelFuture channelFutureFuture;
        Channel channel = channelHandlerContext.getChannel();
        if (!channel.isConnected()) {
            discard(channelHandlerContext);
        }
        while (true) {
            if (!channel.isWritable()) {
                break;
            }
            if (this.currentEvent == null) {
                this.currentEvent = this.queue.poll();
            }
            MessageEvent messageEvent = this.currentEvent;
            if (messageEvent == null) {
                break;
            }
            if (messageEvent.getFuture().isDone()) {
                this.currentEvent = null;
            } else {
                Object message = this.currentEvent.getMessage();
                if (message instanceof ChunkedInput) {
                    ChunkedInput chunkedInput = (ChunkedInput) message;
                    try {
                        Object objNextChunk = chunkedInput.nextChunk();
                        if (objNextChunk == null) {
                            objNextChunk = ChannelBuffers.EMPTY_BUFFER;
                            z = true;
                        } else {
                            z = false;
                        }
                        boolean zIsEndOfInput = chunkedInput.isEndOfInput();
                        final MessageEvent messageEvent2 = this.currentEvent;
                        if (zIsEndOfInput) {
                            this.currentEvent = null;
                            closeInput(chunkedInput);
                            channelFutureFuture = messageEvent2.getFuture();
                        } else {
                            channelFutureFuture = Channels.future(channel);
                            channelFutureFuture.addListener(new ChannelFutureListener() { // from class: org.jboss.netty.handler.stream.ChunkedWriteHandler.1
                                @Override // org.jboss.netty.channel.ChannelFutureListener
                                public void operationComplete(ChannelFuture channelFuture) throws Exception {
                                    if (channelFuture.isSuccess()) {
                                        return;
                                    }
                                    messageEvent2.getFuture().setFailure(channelFuture.getCause());
                                    ChunkedWriteHandler.closeInput((ChunkedInput) messageEvent2.getMessage());
                                }
                            });
                        }
                        Channels.write(channelHandlerContext, channelFutureFuture, objNextChunk, messageEvent2.getRemoteAddress());
                        if (z) {
                            break;
                        }
                    } catch (Throwable th) {
                        MessageEvent messageEvent3 = this.currentEvent;
                        this.currentEvent = null;
                        messageEvent3.getFuture().setFailure(th);
                        Channels.fireExceptionCaught(channelHandlerContext, th);
                        closeInput(chunkedInput);
                    }
                } else {
                    MessageEvent messageEvent4 = this.currentEvent;
                    this.currentEvent = null;
                    channelHandlerContext.sendDownstream(messageEvent4);
                }
            }
            if (!channel.isConnected()) {
                discard(channelHandlerContext);
                break;
            }
        }
    }

    static void closeInput(ChunkedInput chunkedInput) {
        try {
            chunkedInput.close();
        } catch (Throwable th) {
            logger.warn("Failed to close a chunked input.", th);
        }
    }
}
