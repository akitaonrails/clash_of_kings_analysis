package com.appcoins.sdk.billing.helpers;

import android.content.ComponentName;
import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import com.appcoins.billing.AppcoinsBilling;
import com.appcoins.sdk.billing.ConnectionLifeCycle;
import com.appcoins.sdk.billing.LaunchBillingFlowResult;
import com.appcoins.sdk.billing.PurchasesResult;
import com.appcoins.sdk.billing.Repository;
import com.appcoins.sdk.billing.ResponseCode;
import com.appcoins.sdk.billing.SkuDetailsResult;
import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;
import com.appcoins.sdk.billing.service.WalletBillingService;
import com.appcoins.sdk.billing.usecases.RetryFailedRequests;
import com.appcoins.sdk.core.logger.Logger;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
class AppCoinsAndroidBillingRepository implements Repository, ConnectionLifeCycle {
    private final int apiVersion;
    private boolean isServiceReady;
    private final String packageName;
    private AppcoinsBilling service;

    public AppCoinsAndroidBillingRepository(int apiVersion, String packageName) {
        Logger.logInfo(String.format("Initializing apiVersion:%s packageName:%s", Integer.valueOf(apiVersion), packageName));
        this.apiVersion = apiVersion;
        this.packageName = packageName;
    }

    @Override // com.appcoins.sdk.billing.ConnectionLifeCycle
    public void onConnect(ComponentName name, IBinder service, final AppCoinsBillingStateListener listener) {
        Logger.logInfo(String.format("Billing Connected className:%s service:%s", name.getClassName(), service.getClass().getCanonicalName()));
        this.service = new WalletBillingService(service, name.getClassName());
        this.isServiceReady = true;
        RetryFailedRequests.INSTANCE.invoke();
        Logger.logInfo("Billing Connected, notifying client onBillingSetupFinished(ResponseCode.OK)");
        listener.onBillingSetupFinished(ResponseCode.OK.getValue());
    }

    @Override // com.appcoins.sdk.billing.ConnectionLifeCycle
    public void onDisconnect(final AppCoinsBillingStateListener listener) {
        Logger.logInfo("Billing Disconnected, notifying client onBillingServiceDisconnected.");
        this.service = null;
        this.isServiceReady = false;
        listener.onBillingServiceDisconnected();
    }

    @Override // com.appcoins.sdk.billing.Repository
    public PurchasesResult getPurchases(String skuType) throws ServiceConnectionException {
        Logger.logInfo("Executing getPurchases.");
        Logger.logInfo(String.format("Parameters skuType:%s", skuType));
        if (!isReady()) {
            Logger.logError("Service is not ready. Throwing ServiceConnectionException.");
            throw new ServiceConnectionException();
        }
        try {
            Bundle purchases = this.service.getPurchases(this.apiVersion, this.packageName, skuType, null);
            Logger.logDebug("Purchases received: " + purchases.toString());
            PurchasesResult purchasesResultMapPurchases = AndroidBillingMapper.mapPurchases(purchases, skuType);
            Logger.logInfo("PurchasesResult code: " + purchasesResultMapPurchases.getResponseCode());
            return purchasesResultMapPurchases;
        } catch (RemoteException e) {
            Logger.logError("Error getting purchases. ", e);
            throw new ServiceConnectionException(e.getMessage());
        }
    }

    @Override // com.appcoins.sdk.billing.Repository
    public SkuDetailsResult querySkuDetailsAsync(final String skuType, final List<String> sku) throws ServiceConnectionException {
        String strValueOf;
        SkuDetailsResult skuDetailsResultMapBundleToHashMapSkuDetails;
        Logger.logInfo("Executing querySkuDetailsAsync.");
        if (sku == null) {
            strValueOf = "0";
        } else {
            strValueOf = String.valueOf(sku.size());
        }
        Logger.logInfo(String.format("Parameters skuType:%s skuSize:%s", skuType, strValueOf));
        if (!isReady()) {
            Logger.logError("Service is not ready. Throwing ServiceConnectionException.");
            throw new ServiceConnectionException();
        }
        Bundle bundleMapArrayListToBundleSkuDetails = AndroidBillingMapper.mapArrayListToBundleSkuDetails(sku);
        Logger.logDebug("Sku Details bundle to request: " + bundleMapArrayListToBundleSkuDetails);
        do {
            try {
                Bundle skuDetails = this.service.getSkuDetails(this.apiVersion, this.packageName, skuType, bundleMapArrayListToBundleSkuDetails);
                Logger.logDebug("Sku Details received: " + skuDetails.toString());
                skuDetailsResultMapBundleToHashMapSkuDetails = AndroidBillingMapper.mapBundleToHashMapSkuDetails(skuType, skuDetails);
                if (skuDetailsResultMapBundleToHashMapSkuDetails.getResponseCode() == ResponseCode.SERVICE_UNAVAILABLE.getValue()) {
                    Logger.logError("Failed to get SkuDetails request: " + skuDetailsResultMapBundleToHashMapSkuDetails.getResponseCode());
                    Thread.sleep(5000L);
                }
            } catch (Exception e) {
                Logger.logError("Error querySkuDetailsAsync. ", e);
                throw new ServiceConnectionException(e.getMessage());
            }
        } while (skuDetailsResultMapBundleToHashMapSkuDetails.getResponseCode() == ResponseCode.SERVICE_UNAVAILABLE.getValue());
        Logger.logInfo("SkuDetailsResult code: " + skuDetailsResultMapBundleToHashMapSkuDetails.getResponseCode());
        return skuDetailsResultMapBundleToHashMapSkuDetails;
    }

    @Override // com.appcoins.sdk.billing.Repository
    public int consumeAsync(String purchaseToken) throws ServiceConnectionException {
        Logger.logInfo("Executing consumeAsync.");
        Logger.logDebug(String.format("Debuggable parameters purchaseToken:%s ", purchaseToken));
        if (!isReady()) {
            Logger.logError("Service is not ready. Throwing ServiceConnectionException.");
            throw new ServiceConnectionException();
        }
        try {
            int iConsumePurchase = this.service.consumePurchase(this.apiVersion, this.packageName, purchaseToken);
            Logger.logInfo("Consume result: " + iConsumePurchase);
            return iConsumePurchase;
        } catch (RemoteException e) {
            Logger.logError("Error consumeAsync. ", e);
            throw new ServiceConnectionException(e.getMessage());
        }
    }

    @Override // com.appcoins.sdk.billing.Repository
    public LaunchBillingFlowResult launchBillingFlow(String skuType, String sku, String payload, String oemid, String guestWalletId) throws ServiceConnectionException {
        Logger.logInfo("Executing launchBillingFlow.");
        Logger.logInfo(String.format("Parameters skuType:%s sku:%s oemid:%s", skuType, sku, oemid));
        Logger.logDebug(String.format("Debuggable parameters payload:%s guestWalletId:%s", payload, guestWalletId));
        if (!isReady()) {
            Logger.logError("Service is not ready. Throwing ServiceConnectionException.");
            throw new ServiceConnectionException();
        }
        try {
            Bundle buyIntent = this.service.getBuyIntent(this.apiVersion, this.packageName, sku, skuType, payload, oemid, guestWalletId);
            Logger.logDebug("Get Buy Intent bundle: " + buyIntent.toString());
            LaunchBillingFlowResult launchBillingFlowResultMapBundleToHashMapGetIntent = AndroidBillingMapper.mapBundleToHashMapGetIntent(buyIntent);
            Logger.logInfo("LaunchBillingFlowResult code: " + launchBillingFlowResultMapBundleToHashMapGetIntent.getResponseCode());
            return launchBillingFlowResultMapBundleToHashMapGetIntent;
        } catch (RemoteException e) {
            Logger.logError("Error launchBillingFlow. ", e);
            throw new ServiceConnectionException(e.getMessage());
        }
    }

    @Override // com.appcoins.sdk.billing.Repository
    public boolean isReady() {
        return this.isServiceReady;
    }
}
