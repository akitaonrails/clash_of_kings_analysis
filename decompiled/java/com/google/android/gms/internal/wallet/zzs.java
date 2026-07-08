package com.google.android.gms.internal.wallet;

import android.os.Bundle;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.wallet.CreateWalletObjectsRequest;
import com.google.android.gms.wallet.IsReadyToPayRequest;
import com.google.android.gms.wallet.PaymentCardRecognitionIntentRequest;
import com.google.android.gms.wallet.PaymentDataRequest;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wallet@@19.1.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzs extends zza implements IInterface {
    zzs(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.wallet.internal.IOwService");
    }

    public final void zzc(CreateWalletObjectsRequest createWalletObjectsRequest, Bundle bundle, zzu zzuVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzb(parcelZza, createWalletObjectsRequest);
        zzc.zzb(parcelZza, bundle);
        zzc.zzc(parcelZza, zzuVar);
        zzb(6, parcelZza);
    }

    public final void zzd(PaymentCardRecognitionIntentRequest paymentCardRecognitionIntentRequest, Bundle bundle, zzu zzuVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzb(parcelZza, paymentCardRecognitionIntentRequest);
        zzc.zzb(parcelZza, bundle);
        zzc.zzc(parcelZza, zzuVar);
        zzb(24, parcelZza);
    }

    public final void zze(IsReadyToPayRequest isReadyToPayRequest, Bundle bundle, zzu zzuVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzb(parcelZza, isReadyToPayRequest);
        zzc.zzb(parcelZza, bundle);
        zzc.zzc(parcelZza, zzuVar);
        zzb(14, parcelZza);
    }

    public final void zzf(PaymentDataRequest paymentDataRequest, Bundle bundle, zzu zzuVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzb(parcelZza, paymentDataRequest);
        zzc.zzb(parcelZza, bundle);
        zzc.zzc(parcelZza, zzuVar);
        zzb(19, parcelZza);
    }
}
