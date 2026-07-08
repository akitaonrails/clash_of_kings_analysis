package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;

/* JADX INFO: loaded from: classes.dex */
public class ConsumeAsync implements Runnable {
    private final ConsumeResponseListener listener;
    private final Repository repository;
    private final String token;

    public ConsumeAsync(String token, ConsumeResponseListener listener, Repository repository) {
        this.token = token;
        this.listener = listener;
        this.repository = repository;
    }

    @Override // java.lang.Runnable
    public void run() {
        String str = this.token;
        if (str == null || str.isEmpty()) {
            this.listener.onConsumeResponse(ResponseCode.DEVELOPER_ERROR.getValue(), null);
            return;
        }
        try {
            this.listener.onConsumeResponse(this.repository.consumeAsync(this.token), this.token);
        } catch (ServiceConnectionException unused) {
            this.listener.onConsumeResponse(ResponseCode.SERVICE_UNAVAILABLE.getValue(), null);
        }
    }
}
