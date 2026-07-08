package com.appcoins.sdk.billing.service;

import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import com.appcoins.billing.AppcoinsBilling;
import com.appcoins.sdk.billing.helpers.AppcoinsBillingStubHelper;

/* JADX INFO: loaded from: classes.dex */
public class WalletBillingService implements AppcoinsBilling {
    private final AppcoinsBilling service;

    @Override // android.os.IInterface
    public IBinder asBinder() {
        return null;
    }

    public WalletBillingService(IBinder service, String componentName) {
        this.service = AppcoinsBillingStubHelper.Stub.asInterface(service);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException {
        return this.service.getSkuDetails(apiVersion, packageName, type, skusBundle);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException {
        return this.service.isBillingSupported(apiVersion, packageName, type);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws RemoteException {
        return this.service.getBuyIntent(apiVersion, packageName, sku, type, developerPayload, oemid, guestWalletId);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getPurchases(int apiVersion, String packageName, String skuType, String continuationToken) throws RemoteException {
        return this.service.getPurchases(apiVersion, packageName, skuType, continuationToken);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException {
        return this.service.consumePurchase(apiVersion, packageName, purchaseToken);
    }
}
