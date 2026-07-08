package net.aihelp.core.net.mqtt.hawtdispatch.internal;

import net.aihelp.core.net.mqtt.hawtdispatch.Task;

/* JADX INFO: loaded from: classes6.dex */
public interface WorkerPool {
    void execute(Task task);

    WorkerThread[] getThreads();

    void shutdown();

    void start();
}
