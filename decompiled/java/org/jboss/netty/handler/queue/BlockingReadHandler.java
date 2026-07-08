package org.jboss.netty.handler.queue;

import java.io.IOException;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.TimeUnit;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.ChannelStateEvent;
import org.jboss.netty.channel.ExceptionEvent;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.SimpleChannelUpstreamHandler;
import org.jboss.netty.util.internal.IoWorkerRunnable;
import org.jboss.netty.util.internal.LinkedTransferQueue;

/* JADX INFO: loaded from: classes7.dex */
public class BlockingReadHandler<E> extends SimpleChannelUpstreamHandler {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private volatile boolean closed;
    private final BlockingQueue<ChannelEvent> queue;

    public BlockingReadHandler() {
        this(new LinkedTransferQueue());
    }

    public BlockingReadHandler(BlockingQueue<ChannelEvent> blockingQueue) {
        if (blockingQueue == null) {
            throw new NullPointerException("queue");
        }
        this.queue = blockingQueue;
    }

    protected BlockingQueue<ChannelEvent> getQueue() {
        return this.queue;
    }

    public boolean isClosed() {
        return this.closed;
    }

    public E read() throws InterruptedException, IOException {
        ChannelEvent event = readEvent();
        if (event == null) {
            return null;
        }
        if (event instanceof MessageEvent) {
            return getMessage((MessageEvent) event);
        }
        if (event instanceof ExceptionEvent) {
            throw ((IOException) new IOException().initCause(((ExceptionEvent) event).getCause()));
        }
        throw new IllegalStateException();
    }

    public E read(long j, TimeUnit timeUnit) throws InterruptedException, IOException {
        ChannelEvent event = readEvent(j, timeUnit);
        if (event == null) {
            return null;
        }
        if (event instanceof MessageEvent) {
            return getMessage((MessageEvent) event);
        }
        if (event instanceof ExceptionEvent) {
            throw ((IOException) new IOException().initCause(((ExceptionEvent) event).getCause()));
        }
        throw new IllegalStateException();
    }

    public ChannelEvent readEvent() throws InterruptedException {
        detectDeadLock();
        if (isClosed() && getQueue().isEmpty()) {
            return null;
        }
        ChannelEvent channelEventTake = getQueue().take();
        if (channelEventTake instanceof ChannelStateEvent) {
            return null;
        }
        return channelEventTake;
    }

    public ChannelEvent readEvent(long j, TimeUnit timeUnit) throws InterruptedException, BlockingReadTimeoutException {
        detectDeadLock();
        if (isClosed() && getQueue().isEmpty()) {
            return null;
        }
        ChannelEvent channelEventPoll = getQueue().poll(j, timeUnit);
        if (channelEventPoll == null) {
            throw new BlockingReadTimeoutException();
        }
        if (channelEventPoll instanceof ChannelStateEvent) {
            return null;
        }
        return channelEventPoll;
    }

    private void detectDeadLock() {
        if (IoWorkerRunnable.IN_IO_THREAD.get().booleanValue()) {
            throw new IllegalStateException("read*(...) in I/O thread causes a dead lock or sudden performance drop. Implement a state machine or call read*() from a different thread.");
        }
    }

    @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
    public void messageReceived(ChannelHandlerContext channelHandlerContext, MessageEvent messageEvent) throws Exception {
        getQueue().put(messageEvent);
    }

    @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
    public void exceptionCaught(ChannelHandlerContext channelHandlerContext, ExceptionEvent exceptionEvent) throws Exception {
        getQueue().put(exceptionEvent);
    }

    @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
    public void channelClosed(ChannelHandlerContext channelHandlerContext, ChannelStateEvent channelStateEvent) throws Exception {
        this.closed = true;
        getQueue().put(channelStateEvent);
    }

    private E getMessage(MessageEvent messageEvent) {
        return (E) messageEvent.getMessage();
    }
}
