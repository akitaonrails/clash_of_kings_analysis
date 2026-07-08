package net.aihelp.core.net.mqtt.hawtdispatch;

/* JADX INFO: loaded from: classes6.dex */
public interface DispatchObject extends Suspendable {
    DispatchQueue getTargetQueue();

    void setTargetQueue(DispatchQueue dispatchQueue);
}
