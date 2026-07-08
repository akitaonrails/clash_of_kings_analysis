package net.aihelp.core.net.mqtt.client;

/* JADX INFO: loaded from: classes6.dex */
public interface Callback<T> {
    void onFailure(Throwable th);

    void onSuccess(T t);
}
