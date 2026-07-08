package com.appcoins.sdk.billing;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;

/* JADX INFO: loaded from: classes.dex */
public interface AppcoinsBillingClient {
    void consumeAsync(String token, ConsumeResponseListener consumeResponseListener);

    void endConnection();

    ReferralDeeplink getReferralDeeplink();

    boolean isAppUpdateAvailable();

    boolean isReady();

    void launchAppUpdateDialog(Context context);

    void launchAppUpdateStore(Context context);

    int launchBillingFlow(Activity activity, BillingFlowParams billingFlowParams);

    @Deprecated
    boolean onActivityResult(int requestCode, int resultCode, Intent data);

    PurchasesResult queryPurchases(String skuType);

    void querySkuDetailsAsync(SkuDetailsParams skuDetailsParams, SkuDetailsResponseListener onSkuDetailsResponseListener);

    void startConnection(AppCoinsBillingStateListener listener);
}
