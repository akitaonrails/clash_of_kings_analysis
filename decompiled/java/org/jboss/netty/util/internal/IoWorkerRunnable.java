package org.jboss.netty.util.internal;

/* JADX INFO: loaded from: classes7.dex */
public class IoWorkerRunnable implements Runnable {
    public static final ThreadLocal<Boolean> IN_IO_THREAD = new ThreadLocalBoolean();
    private final Runnable runnable;

    public IoWorkerRunnable(Runnable runnable) {
        if (runnable == null) {
            throw new NullPointerException("runnable");
        }
        this.runnable = runnable;
    }

    @Override // java.lang.Runnable
    public void run() {
        ThreadLocal<Boolean> threadLocal = IN_IO_THREAD;
        threadLocal.set(Boolean.TRUE);
        try {
            this.runnable.run();
            threadLocal.remove();
        } catch (Throwable th) {
            IN_IO_THREAD.remove();
            throw th;
        }
    }
}
