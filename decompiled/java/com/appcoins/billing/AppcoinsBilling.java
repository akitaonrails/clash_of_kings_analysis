package com.appcoins.billing;

import android.os.Binder;
import android.os.Bundle;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: loaded from: classes.dex */
public interface AppcoinsBilling extends IInterface {

    public static class Default implements AppcoinsBilling {
        @Override // android.os.IInterface
        public IBinder asBinder() {
            return null;
        }

        @Override // com.appcoins.billing.AppcoinsBilling
        public int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException {
            return 0;
        }

        @Override // com.appcoins.billing.AppcoinsBilling
        public Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws RemoteException {
            return null;
        }

        @Override // com.appcoins.billing.AppcoinsBilling
        public Bundle getPurchases(int apiVersion, String packageName, String type, String continuationToken) throws RemoteException {
            return null;
        }

        @Override // com.appcoins.billing.AppcoinsBilling
        public Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException {
            return null;
        }

        @Override // com.appcoins.billing.AppcoinsBilling
        public int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException {
            return 0;
        }
    }

    int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException;

    Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws RemoteException;

    Bundle getPurchases(int apiVersion, String packageName, String type, String continuationToken) throws RemoteException;

    Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException;

    int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException;

    public static abstract class Stub extends Binder implements AppcoinsBilling {
        private static final String DESCRIPTOR = "com.appcoins.billing.AppcoinsBilling";
        static final int TRANSACTION_consumePurchase = 5;
        static final int TRANSACTION_getBuyIntent = 3;
        static final int TRANSACTION_getPurchases = 4;
        static final int TRANSACTION_getSkuDetails = 2;
        static final int TRANSACTION_isBillingSupported = 1;

        @Override // android.os.IInterface
        public IBinder asBinder() {
            return this;
        }

        public Stub() {
            attachInterface(this, DESCRIPTOR);
        }

        public static AppcoinsBilling asInterface(IBinder obj) {
            if (obj == null) {
                return null;
            }
            IInterface iInterfaceQueryLocalInterface = obj.queryLocalInterface(DESCRIPTOR);
            if (iInterfaceQueryLocalInterface != null && (iInterfaceQueryLocalInterface instanceof AppcoinsBilling)) {
                return (AppcoinsBilling) iInterfaceQueryLocalInterface;
            }
            return new Proxy(obj);
        }

        @Override // android.os.Binder
        public boolean onTransact(int code, Parcel data, Parcel reply, int flags) throws RemoteException {
            if (code == 1) {
                data.enforceInterface(DESCRIPTOR);
                int iIsBillingSupported = isBillingSupported(data.readInt(), data.readString(), data.readString());
                reply.writeNoException();
                reply.writeInt(iIsBillingSupported);
                return true;
            }
            if (code == 2) {
                data.enforceInterface(DESCRIPTOR);
                Bundle skuDetails = getSkuDetails(data.readInt(), data.readString(), data.readString(), data.readInt() != 0 ? (Bundle) Bundle.CREATOR.createFromParcel(data) : null);
                reply.writeNoException();
                if (skuDetails != null) {
                    reply.writeInt(1);
                    skuDetails.writeToParcel(reply, 1);
                } else {
                    reply.writeInt(0);
                }
                return true;
            }
            if (code == 3) {
                data.enforceInterface(DESCRIPTOR);
                Bundle buyIntent = getBuyIntent(data.readInt(), data.readString(), data.readString(), data.readString(), data.readString(), data.readString(), data.readString());
                reply.writeNoException();
                if (buyIntent != null) {
                    reply.writeInt(1);
                    buyIntent.writeToParcel(reply, 1);
                } else {
                    reply.writeInt(0);
                }
                return true;
            }
            if (code == 4) {
                data.enforceInterface(DESCRIPTOR);
                Bundle purchases = getPurchases(data.readInt(), data.readString(), data.readString(), data.readString());
                reply.writeNoException();
                if (purchases != null) {
                    reply.writeInt(1);
                    purchases.writeToParcel(reply, 1);
                } else {
                    reply.writeInt(0);
                }
                return true;
            }
            if (code != 5) {
                if (code == 1598968902) {
                    reply.writeString(DESCRIPTOR);
                    return true;
                }
                return super.onTransact(code, data, reply, flags);
            }
            data.enforceInterface(DESCRIPTOR);
            int iConsumePurchase = consumePurchase(data.readInt(), data.readString(), data.readString());
            reply.writeNoException();
            reply.writeInt(iConsumePurchase);
            return true;
        }

        private static class Proxy implements AppcoinsBilling {
            public static AppcoinsBilling sDefaultImpl;
            private IBinder mRemote;

            Proxy(IBinder remote) {
                this.mRemote = remote;
            }

            @Override // android.os.IInterface
            public IBinder asBinder() {
                return this.mRemote;
            }

            public String getInterfaceDescriptor() {
                return Stub.DESCRIPTOR;
            }

            @Override // com.appcoins.billing.AppcoinsBilling
            public int isBillingSupported(int apiVersion, String packageName, String type) throws RemoteException {
                Parcel parcelObtain = Parcel.obtain();
                Parcel parcelObtain2 = Parcel.obtain();
                try {
                    parcelObtain.writeInterfaceToken(Stub.DESCRIPTOR);
                    parcelObtain.writeInt(apiVersion);
                    parcelObtain.writeString(packageName);
                    parcelObtain.writeString(type);
                    if (!this.mRemote.transact(1, parcelObtain, parcelObtain2, 0) && Stub.getDefaultImpl() != null) {
                        return Stub.getDefaultImpl().isBillingSupported(apiVersion, packageName, type);
                    }
                    parcelObtain2.readException();
                    return parcelObtain2.readInt();
                } finally {
                    parcelObtain2.recycle();
                    parcelObtain.recycle();
                }
            }

            @Override // com.appcoins.billing.AppcoinsBilling
            public Bundle getSkuDetails(int apiVersion, String packageName, String type, Bundle skusBundle) throws RemoteException {
                Parcel parcelObtain = Parcel.obtain();
                Parcel parcelObtain2 = Parcel.obtain();
                try {
                    parcelObtain.writeInterfaceToken(Stub.DESCRIPTOR);
                    parcelObtain.writeInt(apiVersion);
                    parcelObtain.writeString(packageName);
                    parcelObtain.writeString(type);
                    if (skusBundle != null) {
                        parcelObtain.writeInt(1);
                        skusBundle.writeToParcel(parcelObtain, 0);
                    } else {
                        parcelObtain.writeInt(0);
                    }
                    if (!this.mRemote.transact(2, parcelObtain, parcelObtain2, 0) && Stub.getDefaultImpl() != null) {
                        return Stub.getDefaultImpl().getSkuDetails(apiVersion, packageName, type, skusBundle);
                    }
                    parcelObtain2.readException();
                    return parcelObtain2.readInt() != 0 ? (Bundle) Bundle.CREATOR.createFromParcel(parcelObtain2) : null;
                } finally {
                    parcelObtain2.recycle();
                    parcelObtain.recycle();
                }
            }

            @Override // com.appcoins.billing.AppcoinsBilling
            public Bundle getBuyIntent(int apiVersion, String packageName, String sku, String type, String developerPayload, String oemid, String guestWalletId) throws Throwable {
                Parcel parcelObtain = Parcel.obtain();
                Parcel parcelObtain2 = Parcel.obtain();
                try {
                    parcelObtain.writeInterfaceToken(Stub.DESCRIPTOR);
                    parcelObtain.writeInt(apiVersion);
                    parcelObtain.writeString(packageName);
                    parcelObtain.writeString(sku);
                    parcelObtain.writeString(type);
                    parcelObtain.writeString(developerPayload);
                    parcelObtain.writeString(oemid);
                    parcelObtain.writeString(guestWalletId);
                    try {
                        if (!this.mRemote.transact(3, parcelObtain, parcelObtain2, 0) && Stub.getDefaultImpl() != null) {
                            Bundle buyIntent = Stub.getDefaultImpl().getBuyIntent(apiVersion, packageName, sku, type, developerPayload, oemid, guestWalletId);
                            parcelObtain2.recycle();
                            parcelObtain.recycle();
                            return buyIntent;
                        }
                        parcelObtain2.readException();
                        Bundle bundle = parcelObtain2.readInt() != 0 ? (Bundle) Bundle.CREATOR.createFromParcel(parcelObtain2) : null;
                        parcelObtain2.recycle();
                        parcelObtain.recycle();
                        return bundle;
                    } catch (Throwable th) {
                        th = th;
                        parcelObtain2.recycle();
                        parcelObtain.recycle();
                        throw th;
                    }
                } catch (Throwable th2) {
                    th = th2;
                }
            }

            @Override // com.appcoins.billing.AppcoinsBilling
            public Bundle getPurchases(int apiVersion, String packageName, String type, String continuationToken) throws RemoteException {
                Parcel parcelObtain = Parcel.obtain();
                Parcel parcelObtain2 = Parcel.obtain();
                try {
                    parcelObtain.writeInterfaceToken(Stub.DESCRIPTOR);
                    parcelObtain.writeInt(apiVersion);
                    parcelObtain.writeString(packageName);
                    parcelObtain.writeString(type);
                    parcelObtain.writeString(continuationToken);
                    if (!this.mRemote.transact(4, parcelObtain, parcelObtain2, 0) && Stub.getDefaultImpl() != null) {
                        return Stub.getDefaultImpl().getPurchases(apiVersion, packageName, type, continuationToken);
                    }
                    parcelObtain2.readException();
                    return parcelObtain2.readInt() != 0 ? (Bundle) Bundle.CREATOR.createFromParcel(parcelObtain2) : null;
                } finally {
                    parcelObtain2.recycle();
                    parcelObtain.recycle();
                }
            }

            @Override // com.appcoins.billing.AppcoinsBilling
            public int consumePurchase(int apiVersion, String packageName, String purchaseToken) throws RemoteException {
                Parcel parcelObtain = Parcel.obtain();
                Parcel parcelObtain2 = Parcel.obtain();
                try {
                    parcelObtain.writeInterfaceToken(Stub.DESCRIPTOR);
                    parcelObtain.writeInt(apiVersion);
                    parcelObtain.writeString(packageName);
                    parcelObtain.writeString(purchaseToken);
                    if (!this.mRemote.transact(5, parcelObtain, parcelObtain2, 0) && Stub.getDefaultImpl() != null) {
                        return Stub.getDefaultImpl().consumePurchase(apiVersion, packageName, purchaseToken);
                    }
                    parcelObtain2.readException();
                    return parcelObtain2.readInt();
                } finally {
                    parcelObtain2.recycle();
                    parcelObtain.recycle();
                }
            }
        }

        public static boolean setDefaultImpl(AppcoinsBilling impl) {
            if (Proxy.sDefaultImpl != null) {
                throw new IllegalStateException("setDefaultImpl() called twice");
            }
            if (impl == null) {
                return false;
            }
            Proxy.sDefaultImpl = impl;
            return true;
        }

        public static AppcoinsBilling getDefaultImpl() {
            return Proxy.sDefaultImpl;
        }
    }
}
