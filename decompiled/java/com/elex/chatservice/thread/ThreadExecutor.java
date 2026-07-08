package com.elex.chatservice.thread;

import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.RejectedExecutionHandler;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes3.dex */
public class ThreadExecutor extends ThreadPoolExecutor {
    private static final int CORE_POOL_SIZE = 2;
    private static final int KEEP_ALIVE_TIME = 2;
    private static final int MAX_NUM_POOL_SIZE = Runtime.getRuntime().availableProcessors() * 3;
    private static final ThreadFactory sThreadFactory = new ThreadFactory() { // from class: com.elex.chatservice.thread.ThreadExecutor.1
        private final AtomicInteger mCount = new AtomicInteger(1);

        @Override // java.util.concurrent.ThreadFactory
        public Thread newThread(Runnable runnable) {
            return new Thread(runnable, "ThreadExecutor #" + this.mCount.getAndIncrement());
        }
    };

    private static class HolderClass {
        private static final ThreadExecutor instance = new ThreadExecutor(2, ThreadExecutor.MAX_NUM_POOL_SIZE, 2, TimeUnit.SECONDS, new LinkedBlockingQueue(), ThreadExecutor.sThreadFactory);

        private HolderClass() {
        }
    }

    public ThreadExecutor(int i, int i2, long j, TimeUnit timeUnit, BlockingQueue<Runnable> blockingQueue, ThreadFactory threadFactory) {
        super(i, i2, j, timeUnit, blockingQueue, threadFactory);
        setRejectedExecutionHandler(new RejectedExecutionHandler() { // from class: com.elex.chatservice.thread.ThreadExecutor$$ExternalSyntheticLambda0
            @Override // java.util.concurrent.RejectedExecutionHandler
            public final void rejectedExecution(Runnable runnable, ThreadPoolExecutor threadPoolExecutor) {
                ThreadExecutor.lambda$new$0(runnable, threadPoolExecutor);
            }
        });
    }

    static /* synthetic */ void lambda$new$0(Runnable runnable, ThreadPoolExecutor threadPoolExecutor) {
        if (threadPoolExecutor.isShutdown()) {
            return;
        }
        threadPoolExecutor.getQueue().poll();
        threadPoolExecutor.execute(runnable);
    }

    public static ThreadExecutor getInstance() {
        return HolderClass.instance;
    }

    @Override // java.util.concurrent.ThreadPoolExecutor, java.util.concurrent.Executor
    public void execute(Runnable runnable) {
        super.execute(runnable);
    }
}
