package com.appcoins.sdk.billing;

import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import com.appcoins.billing.AppcoinsBilling;
import com.appcoins.communication.SyncIpcMessageRequester;
import java.io.Serializable;

/* JADX INFO: loaded from: classes.dex */
public class UriCommunicationAppcoinsBilling implements AppcoinsBilling, Serializable {
    private final SyncIpcMessageRequester messageRequester;

    @Override // android.os.IInterface
    public IBinder asBinder() {
        return null;
    }

    public UriCommunicationAppcoinsBilling(SyncIpcMessageRequester messageRequester) {
        this.messageRequester = messageRequester;
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("API_VERSION", apiVersion);
        bundle.putString("PACKAGE_NAME", packageName);
        bundle.putString("BILLING_TYPE", type);
        return callMethod(0, bundle).getInt("RESULT_VALUE");
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("API_VERSION", apiVersion);
        bundle.putString("PACKAGE_NAME", packageName);
        bundle.putString("BILLING_TYPE", type);
        bundle.putParcelable("SKUS_BUNDLE", skusBundle);
        return callMethod(1, bundle).getBundle("RESULT_VALUE");
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("API_VERSION", apiVersion);
        bundle.putString("PACKAGE_NAME", packageName);
        bundle.putString("BILLING_SKU", sku);
        bundle.putString("BILLING_TYPE", type);
        bundle.putString("DEVELOPER_PAYLOAD", developerPayload);
        bundle.putString("OEMID", oemid);
        bundle.putString("GUEST_WALLET_ID", guestWalletId);
        return callMethod(3, bundle).getBundle("RESULT_VALUE");
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public Bundle getPurchases(int apiVersion, String packageName, String type, String continuationToken) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("API_VERSION", apiVersion);
        bundle.putString("PACKAGE_NAME", packageName);
        bundle.putString("BILLING_TYPE", type);
        bundle.putString("CONTINUATION_TOKEN", continuationToken);
        return callMethod(2, bundle).getBundle("RESULT_VALUE");
    }

    @Override // com.appcoins.billing.AppcoinsBilling
    public int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("API_VERSION", apiVersion);
        bundle.putString("PACKAGE_NAME", packageName);
        bundle.putString("PURCHASE_TOKEN", purchaseToken);
        return callMethod(4, bundle).getInt("RESULT_VALUE");
    }

    private Bundle callMethod(int methodId, Bundle arguments) throws RemoteException {
        try {
            return (Bundle) this.messageRequester.sendMessage(methodId, arguments);
        } catch (Exception e) {
            throw handleRemoteExceptionThrow(e);
        }
    }

    private RemoteException handleRemoteExceptionThrow(Exception e) {
        return new RemoteException(e.getLocalizedMessage());
    }
}
