package com.google.android.gms.cast.internal;

import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.common.api.internal.IStatusCallback;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class zzak extends com.google.android.gms.internal.cast.zza implements IInterface {
    zzak(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.cast.internal.ICastService");
    }

    public final void zze(IStatusCallback iStatusCallback, String[] strArr, String str, List list) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.cast.zzc.zzf(parcelZza, iStatusCallback);
        parcelZza.writeStringArray(strArr);
        parcelZza.writeString(str);
        parcelZza.writeTypedList(null);
        zzd(2, parcelZza);
    }

    public final void zzf(zzag zzagVar, String[] strArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.cast.zzc.zzf(parcelZza, zzagVar);
        parcelZza.writeStringArray(strArr);
        zzd(5, parcelZza);
    }

    public final void zzg(zzag zzagVar, String[] strArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.cast.zzc.zzf(parcelZza, zzagVar);
        parcelZza.writeStringArray(strArr);
        zzd(7, parcelZza);
    }

    public final void zzh(zzag zzagVar, String[] strArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.cast.zzc.zzf(parcelZza, zzagVar);
        parcelZza.writeStringArray(strArr);
        zzd(6, parcelZza);
    }
}
