package com.appcoins.sdk.billing;

import android.content.Intent;

/* JADX INFO: loaded from: classes.dex */
public class LaunchBillingFlowResult {
    private final Intent buyIntent;
    private final int responseCode;

    public LaunchBillingFlowResult(int responseCode, Intent buyIntent) {
        this.responseCode = responseCode;
        this.buyIntent = buyIntent;
    }

    public int getResponseCode() {
        return this.responseCode;
    }

    public Intent getBuyIntent() {
        return this.buyIntent;
    }
}
