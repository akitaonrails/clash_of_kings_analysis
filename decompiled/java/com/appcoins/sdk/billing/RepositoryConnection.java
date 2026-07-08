package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;

/* JADX INFO: loaded from: classes.dex */
public interface RepositoryConnection {
    void endConnection();

    void startConnection(final AppCoinsBillingStateListener listener);
}
