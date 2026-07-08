package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;
import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;
import java.util.Collections;

/* JADX INFO: loaded from: classes.dex */
public class AppCoinsBilling implements Billing {
    private final byte[] base64DecodedPublicKey;
    private Thread querySkuDetailsThread = null;
    private final Repository repository;

    public AppCoinsBilling(Repository repository, byte[] base64DecodedPublicKey) {
        this.repository = repository;
        this.base64DecodedPublicKey = base64DecodedPublicKey;
    }

    @Override // com.appcoins.sdk.billing.Billing
    public PurchasesResult queryPurchases(String skuType) {
        try {
            PurchasesResult purchases = this.repository.getPurchases(skuType);
            if (purchases.getResponseCode() != ResponseCode.OK.getValue()) {
                return new PurchasesResult(new ArrayList(), purchases.getResponseCode());
            }
            ArrayList arrayList = new ArrayList();
            for (Purchase purchase : purchases.getPurchases()) {
                if (!verifyPurchase(purchase.getOriginalJson(), purchase.getSignature())) {
                    arrayList.add(purchase);
                    return new PurchasesResult(Collections.emptyList(), ResponseCode.ERROR.getValue());
                }
            }
            if (!arrayList.isEmpty()) {
                purchases.getPurchases().removeAll(arrayList);
            }
            return purchases;
        } catch (ServiceConnectionException unused) {
            return new PurchasesResult(Collections.emptyList(), ResponseCode.SERVICE_UNAVAILABLE.getValue());
        }
    }

    @Override // com.appcoins.sdk.billing.Billing
    public boolean verifyPurchase(String purchaseData, byte[] decodeSignature) {
        return Security.verifyPurchase(this.base64DecodedPublicKey, purchaseData, decodeSignature);
    }

    @Override // com.appcoins.sdk.billing.Billing
    public void querySkuDetailsAsync(SkuDetailsParams skuDetailsParams, SkuDetailsResponseListener onSkuDetailsResponseListener) {
        stopPreviousSkuDetailsRequests();
        Thread thread = new Thread(new SkuDetailsAsync(skuDetailsParams, onSkuDetailsResponseListener, this.repository));
        this.querySkuDetailsThread = thread;
        thread.start();
    }

    private void stopPreviousSkuDetailsRequests() {
        try {
            this.querySkuDetailsThread.stop();
        } catch (Exception e) {
            Logger.logWarning("Failed to stop previous SkuDetails Request Thread: " + e);
        }
    }

    @Override // com.appcoins.sdk.billing.Billing
    public void consumeAsync(String purchaseToken, ConsumeResponseListener listener) {
        new Thread(new ConsumeAsync(purchaseToken, listener, this.repository)).start();
    }

    @Override // com.appcoins.sdk.billing.Billing
    public LaunchBillingFlowResult launchBillingFlow(BillingFlowParams params, String payload, String oemid, String guestWalletId) throws ServiceConnectionException {
        try {
            return this.repository.launchBillingFlow(params.getSkuType(), params.getSku(), payload, oemid, guestWalletId);
        } catch (ServiceConnectionException e) {
            Logger.logError("Service is not ready to launch billing flow. " + e);
            throw new ServiceConnectionException(e.getMessage());
        }
    }

    @Override // com.appcoins.sdk.billing.Billing
    public boolean isReady() {
        return this.repository.isReady();
    }
}
