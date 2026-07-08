package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;
import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
public class SkuDetailsAsync implements Runnable {
    private final Repository repository;
    private final SkuDetailsParams skuDetailsParams;
    private final SkuDetailsResponseListener skuDetailsResponseListener;

    public SkuDetailsAsync(SkuDetailsParams skuDetailsParams, SkuDetailsResponseListener skuDetailsResponseListener, Repository repository) {
        this.skuDetailsParams = skuDetailsParams;
        this.skuDetailsResponseListener = skuDetailsResponseListener;
        this.repository = repository;
    }

    @Override // java.lang.Runnable
    public void run() {
        try {
            SkuDetailsResult skuDetails = getSkuDetails();
            this.skuDetailsResponseListener.onSkuDetailsResponse(skuDetails.getResponseCode(), skuDetails.getSkuDetailsList());
        } catch (ServiceConnectionException e) {
            Logger.logError("Service is not ready to request SkuDetails: " + e);
            this.skuDetailsResponseListener.onSkuDetailsResponse(ResponseCode.SERVICE_UNAVAILABLE.getValue(), new ArrayList());
        }
    }

    private SkuDetailsResult getSkuDetails() throws ServiceConnectionException {
        return this.repository.querySkuDetailsAsync(this.skuDetailsParams.getItemType(), this.skuDetailsParams.getMoreItemSkus());
    }
}
