package net.aihelp.core.util.concurrent;

/* JADX INFO: loaded from: classes6.dex */
public interface ApiExecutor {
    void awaitForSyncExecution();

    void runAsync(Runnable runnable);

    void runAsyncDelayed(Runnable runnable, long j);

    void runOnUiThread(Runnable runnable);

    void runSync(Runnable runnable);

    void runSyncDelayed(Runnable runnable, long j);
}
