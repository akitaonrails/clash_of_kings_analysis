package com.appcoins.sdk.billing.listeners;

/* JADX INFO: loaded from: classes.dex */
public interface AppCoinsBillingStateListener {
    void onBillingServiceDisconnected();

    void onBillingSetupFinished(int responseCode);
}
