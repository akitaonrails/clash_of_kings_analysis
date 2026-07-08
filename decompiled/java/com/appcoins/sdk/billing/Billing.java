package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;

/* JADX INFO: loaded from: classes.dex */
public interface Billing {
    void consumeAsync(String purchaseToken, ConsumeResponseListener listener);

    boolean isReady();

    LaunchBillingFlowResult launchBillingFlow(BillingFlowParams params, String payload, String oemid, String guestWalletId) throws ServiceConnectionException;

    PurchasesResult queryPurchases(String skuType);

    void querySkuDetailsAsync(SkuDetailsParams skuDetailsParams, SkuDetailsResponseListener onSkuDetailsResponseListener);

    boolean verifyPurchase(String purchaseData, byte[] decodeSignature);
}
