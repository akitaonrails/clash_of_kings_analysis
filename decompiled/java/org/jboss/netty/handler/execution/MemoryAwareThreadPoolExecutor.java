package org.jboss.netty.handler.execution;

import java.util.concurrent.ConcurrentMap;
import java.util.concurrent.Executors;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.RejectedExecutionHandler;
import java.util.concurrent.Semaphore;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelEvent;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.ChannelState;
import org.jboss.netty.channel.ChannelStateEvent;
import org.jboss.netty.channel.WriteCompletionEvent;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.DefaultObjectSizeEstimator;
import org.jboss.netty.util.ObjectSizeEstimator;
import org.jboss.netty.util.internal.ConcurrentIdentityHashMap;
import org.jboss.netty.util.internal.LinkedTransferQueue;
import org.jboss.netty.util.internal.SharedResourceMisuseDetector;

/* JADX INFO: loaded from: classes7.dex */
public class MemoryAwareThreadPoolExecutor extends ThreadPoolExecutor {
    private static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) MemoryAwareThreadPoolExecutor.class);
    private static final SharedResourceMisuseDetector misuseDetector = new SharedResourceMisuseDetector(MemoryAwareThreadPoolExecutor.class);
    private final ConcurrentMap<Channel, AtomicLong> channelCounters;
    private final Semaphore semaphore;
    private volatile Settings settings;
    private final AtomicLong totalCounter;

    public MemoryAwareThreadPoolExecutor(int i, long j, long j2) {
        this(i, j, j2, 30L, TimeUnit.SECONDS);
    }

    public MemoryAwareThreadPoolExecutor(int i, long j, long j2, long j3, TimeUnit timeUnit) {
        this(i, j, j2, j3, timeUnit, Executors.defaultThreadFactory());
    }

    public MemoryAwareThreadPoolExecutor(int i, long j, long j2, long j3, TimeUnit timeUnit, ThreadFactory threadFactory) {
        this(i, j, j2, j3, timeUnit, new DefaultObjectSizeEstimator(), threadFactory);
    }

    public MemoryAwareThreadPoolExecutor(int i, long j, long j2, long j3, TimeUnit timeUnit, ObjectSizeEstimator objectSizeEstimator, ThreadFactory threadFactory) {
        super(i, i, j3, timeUnit, new LinkedTransferQueue(), threadFactory, new NewThreadRunsPolicy());
        this.channelCounters = new ConcurrentIdentityHashMap();
        this.totalCounter = new AtomicLong();
        this.semaphore = new Semaphore(0);
        if (objectSizeEstimator == null) {
            throw new NullPointerException("objectSizeEstimator");
        }
        if (j < 0) {
            throw new IllegalArgumentException("maxChannelMemorySize: " + j);
        }
        if (j2 < 0) {
            throw new IllegalArgumentException("maxTotalMemorySize: " + j2);
        }
        try {
            getClass().getMethod("allowCoreThreadTimeOut", Boolean.TYPE).invoke(this, Boolean.TRUE);
        } catch (Throwable unused) {
            logger.debug("ThreadPoolExecutor.allowCoreThreadTimeOut() is not supported in this platform.");
        }
        this.settings = new Settings(objectSizeEstimator, j, j2);
        misuseDetector.increase();
    }

    @Override // java.util.concurrent.ThreadPoolExecutor
    protected void terminated() {
        super.terminated();
        misuseDetector.decrease();
    }

    public ObjectSizeEstimator getObjectSizeEstimator() {
        return this.settings.objectSizeEstimator;
    }

    public void setObjectSizeEstimator(ObjectSizeEstimator objectSizeEstimator) {
        if (objectSizeEstimator == null) {
            throw new NullPointerException("objectSizeEstimator");
        }
        this.settings = new Settings(objectSizeEstimator, this.settings.maxChannelMemorySize, this.settings.maxTotalMemorySize);
    }

    public long getMaxChannelMemorySize() {
        return this.settings.maxChannelMemorySize;
    }

    public void setMaxChannelMemorySize(long j) {
        if (j < 0) {
            throw new IllegalArgumentException("maxChannelMemorySize: " + j);
        }
        if (getTaskCount() > 0) {
            throw new IllegalStateException("can't be changed after a task is executed");
        }
        this.settings = new Settings(this.settings.objectSizeEstimator, j, this.settings.maxTotalMemorySize);
    }

    public long getMaxTotalMemorySize() {
        return this.settings.maxTotalMemorySize;
    }

    public void setMaxTotalMemorySize(long j) {
        if (j < 0) {
            throw new IllegalArgumentException("maxTotalMemorySize: " + j);
        }
        if (getTaskCount() > 0) {
            throw new IllegalStateException("can't be changed after a task is executed");
        }
        this.settings = new Settings(this.settings.objectSizeEstimator, this.settings.maxChannelMemorySize, j);
    }

    @Override // java.util.concurrent.ThreadPoolExecutor, java.util.concurrent.Executor
    public void execute(Runnable runnable) {
        if (!(runnable instanceof ChannelEventRunnable)) {
            runnable = new MemoryAwareRunnable(runnable);
        }
        boolean zIncreaseCounter = increaseCounter(runnable);
        doExecute(runnable);
        if (zIncreaseCounter) {
            this.semaphore.acquireUninterruptibly();
        }
    }

    protected void doExecute(Runnable runnable) {
        doUnorderedExecute(runnable);
    }

    protected final void doUnorderedExecute(Runnable runnable) {
        super.execute(runnable);
    }

    @Override // java.util.concurrent.ThreadPoolExecutor
    public boolean remove(Runnable runnable) {
        boolean zRemove = super.remove(runnable);
        if (zRemove) {
            decreaseCounter(runnable);
        }
        return zRemove;
    }

    @Override // java.util.concurrent.ThreadPoolExecutor
    protected void beforeExecute(Thread thread, Runnable runnable) {
        super.beforeExecute(thread, runnable);
        decreaseCounter(runnable);
    }

    protected boolean increaseCounter(Runnable runnable) {
        if (!shouldCount(runnable)) {
            return false;
        }
        Settings settings = this.settings;
        long j = settings.maxTotalMemorySize;
        long j2 = settings.maxChannelMemorySize;
        int iEstimateSize = settings.objectSizeEstimator.estimateSize(runnable);
        long j3 = iEstimateSize;
        long jAddAndGet = this.totalCounter.addAndGet(j3);
        if (runnable instanceof ChannelEventRunnable) {
            ChannelEventRunnable channelEventRunnable = (ChannelEventRunnable) runnable;
            channelEventRunnable.estimatedSize = iEstimateSize;
            Channel channel = channelEventRunnable.getEvent().getChannel();
            long jAddAndGet2 = getChannelCounter(channel).addAndGet(j3);
            if (j2 != 0 && jAddAndGet2 >= j2 && channel.isOpen() && channel.isReadable()) {
                ChannelHandlerContext context = channelEventRunnable.getContext();
                if (context.getHandler() instanceof ExecutionHandler) {
                    context.setAttachment(Boolean.TRUE);
                }
                channel.setReadable(false);
            }
        } else {
            ((MemoryAwareRunnable) runnable).estimatedSize = iEstimateSize;
        }
        return j != 0 && jAddAndGet >= j;
    }

    protected void decreaseCounter(Runnable runnable) {
        int i;
        if (shouldCount(runnable)) {
            Settings settings = this.settings;
            long j = settings.maxTotalMemorySize;
            long j2 = settings.maxChannelMemorySize;
            boolean z = runnable instanceof ChannelEventRunnable;
            if (z) {
                i = ((ChannelEventRunnable) runnable).estimatedSize;
            } else {
                i = ((MemoryAwareRunnable) runnable).estimatedSize;
            }
            long j3 = -i;
            long jAddAndGet = this.totalCounter.addAndGet(j3);
            if (j != 0 && jAddAndGet + ((long) i) >= j) {
                while (this.semaphore.hasQueuedThreads()) {
                    this.semaphore.release();
                }
            }
            if (z) {
                ChannelEventRunnable channelEventRunnable = (ChannelEventRunnable) runnable;
                Channel channel = channelEventRunnable.getEvent().getChannel();
                long jAddAndGet2 = getChannelCounter(channel).addAndGet(j3);
                if (j2 == 0 || jAddAndGet2 >= j2 || !channel.isOpen() || channel.isReadable()) {
                    return;
                }
                ChannelHandlerContext context = channelEventRunnable.getContext();
                if (context.getHandler() instanceof ExecutionHandler) {
                    context.setAttachment(null);
                }
                channel.setReadable(true);
            }
        }
    }

    private AtomicLong getChannelCounter(Channel channel) {
        AtomicLong atomicLongPutIfAbsent;
        AtomicLong atomicLong = this.channelCounters.get(channel);
        if (atomicLong == null && (atomicLongPutIfAbsent = this.channelCounters.putIfAbsent(channel, (atomicLong = new AtomicLong()))) != null) {
            atomicLong = atomicLongPutIfAbsent;
        }
        if (!channel.isOpen()) {
            this.channelCounters.remove(channel);
        }
        return atomicLong;
    }

    protected boolean shouldCount(Runnable runnable) {
        if (!(runnable instanceof ChannelEventRunnable)) {
            return true;
        }
        ChannelEvent event = ((ChannelEventRunnable) runnable).getEvent();
        if (event instanceof WriteCompletionEvent) {
            return false;
        }
        return ((event instanceof ChannelStateEvent) && ((ChannelStateEvent) event).getState() == ChannelState.INTEREST_OPS) ? false : true;
    }

    private static final class Settings {
        final long maxChannelMemorySize;
        final long maxTotalMemorySize;
        final ObjectSizeEstimator objectSizeEstimator;

        Settings(ObjectSizeEstimator objectSizeEstimator, long j, long j2) {
            this.objectSizeEstimator = objectSizeEstimator;
            this.maxChannelMemorySize = j;
            this.maxTotalMemorySize = j2;
        }
    }

    private static final class NewThreadRunsPolicy implements RejectedExecutionHandler {
        NewThreadRunsPolicy() {
        }

        @Override // java.util.concurrent.RejectedExecutionHandler
        public void rejectedExecution(Runnable runnable, ThreadPoolExecutor threadPoolExecutor) {
            try {
                new Thread(runnable, "Temporary task executor").start();
            } catch (Throwable th) {
                throw new RejectedExecutionException("Failed to start a new thread", th);
            }
        }
    }

    private static final class MemoryAwareRunnable implements Runnable {
        int estimatedSize;
        final Runnable task;

        MemoryAwareRunnable(Runnable runnable) {
            this.task = runnable;
        }

        @Override // java.lang.Runnable
        public void run() {
            this.task.run();
        }
    }
}
