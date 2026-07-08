package net.aihelp.core.net.mqtt.hawtdispatch;

/* JADX INFO: loaded from: classes6.dex */
public interface Suspendable {
    boolean isSuspended();

    void resume();

    void suspend();
}
