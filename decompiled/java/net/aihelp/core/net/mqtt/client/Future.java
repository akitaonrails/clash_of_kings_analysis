package net.aihelp.core.net.mqtt.client;

import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes6.dex */
public interface Future<T> {
    T await() throws Exception;

    T await(long j, TimeUnit timeUnit) throws Exception;

    void then(Callback<T> callback);
}
