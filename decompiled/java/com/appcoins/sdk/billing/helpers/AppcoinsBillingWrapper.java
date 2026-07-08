package com.appcoins.sdk.billing.helpers;

import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import com.appcoins.billing.AppcoinsBilling;
import com.appcoins.sdk.billing.ResponseCode;
import com.appcoins.sdk.billing.managers.ProductV2Manager;
import com.appcoins.sdk.billing.mappers.PurchasesBundleMapper;
import com.appcoins.sdk.billing.utils.AppcoinsBillingConstants;
import com.appcoins.sdk.core.logger.Logger;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
class AppcoinsBillingWrapper implements AppcoinsBilling, Serializable {
    final AppcoinsBilling appcoinsBilling;
    private final String walletId;

    AppcoinsBillingWrapper(AppcoinsBilling appcoinsBilling, String walletId) {
        this.appcoinsBilling = appcoinsBilling;
        this.walletId = walletId;
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException {
        pingConnection(apiVersion, packageName, type);
        return this.appcoinsBilling.isBillingSupported(apiVersion, packageName, type);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException {
        return this.appcoinsBilling.getSkuDetails(apiVersion, packageName, type, skusBundle);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws RemoteException {
        Bundle buyIntent = this.appcoinsBilling.getBuyIntent(apiVersion, packageName, sku, type, developerPayload, oemid, guestWalletId);
        if (buyIntent == null) {
            buyIntent = new Bundle();
            buyIntent.putInt("RESPONSE_CODE", ResponseCode.SERVICE_UNAVAILABLE.getValue());
        }
        return WalletUtils.INSTANCE.startWalletPayment(buyIntent, type);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getPurchases(int apiVersion, String packageName, String type, String continuationToken) throws RemoteException {
        Bundle purchases = this.appcoinsBilling.getPurchases(apiVersion, packageName, type, continuationToken);
        if (this.walletId == null) {
            return purchases;
        }
        ArrayList<String> stringArrayList = purchases.getStringArrayList(AppcoinsBillingConstants.INAPP_PURCHASE_ID_LIST);
        ArrayList<String> stringArrayList2 = purchases.getStringArrayList("INAPP_PURCHASE_ITEM_LIST");
        ArrayList<String> stringArrayList3 = purchases.getStringArrayList("INAPP_PURCHASE_DATA_LIST");
        ArrayList<String> stringArrayList4 = purchases.getStringArrayList("INAPP_DATA_SIGNATURE_LIST");
        return new PurchasesBundleMapper().mapGuestPurchases(purchases, ProductV2Manager.INSTANCE.getPurchasesSync(packageName, this.walletId, type), stringArrayList, stringArrayList2, stringArrayList3, stringArrayList4);
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException {
        if (this.appcoinsBilling.consumePurchase(apiVersion, packageName, purchaseToken) == ResponseCode.OK.getValue()) {
            return ResponseCode.OK.getValue();
        }
        if (consumeGuestPurchase(this.walletId, apiVersion, packageName, purchaseToken) == ResponseCode.OK.getValue()) {
            return ResponseCode.OK.getValue();
        }
        return ResponseCode.ERROR.getValue();
    }

    @Override // android.os.IInterface
    public IBinder asBinder() {
        return this.appcoinsBilling.asBinder();
    }

    private int consumeGuestPurchase(String walletId, int apiVersion, String packageName, String purchaseToken) {
        int value = ResponseCode.ERROR.getValue();
        return (walletId == null || apiVersion != 3) ? value : ProductV2Manager.INSTANCE.consumePurchase(this.walletId, packageName, purchaseToken);
    }

    private void pingConnection(final int apiVersion, final String packageName, final String type) {
        Executors.newSingleThreadScheduledExecutor().scheduleWithFixedDelay(new Runnable() { // from class: com.appcoins.sdk.billing.helpers.AppcoinsBillingWrapper$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m274x45cfb7fb(apiVersion, packageName, type);
            }
        }, 0L, 60L, TimeUnit.SECONDS);
    }

    /* JADX INFO: renamed from: lambda$pingConnection$0$com-appcoins-sdk-billing-helpers-AppcoinsBillingWrapper, reason: not valid java name */
    /* synthetic */ void m274x45cfb7fb(int i, String str, String str2) {
        try {
            this.appcoinsBilling.isBillingSupported(i, str, str2);
        } catch (RemoteException e) {
            Logger.logWarning("Failed to ping Billing connection: " + e);
        }
    }
}
