package net.aihelp.core.net.mqtt.hawtdispatch.internal;

import net.aihelp.core.net.mqtt.hawtdispatch.Metrics;
import net.aihelp.core.net.mqtt.hawtdispatch.Task;

/* JADX INFO: loaded from: classes6.dex */
public abstract class MetricsCollector {
    public abstract Metrics metrics();

    public abstract Task track(Task task);
}
