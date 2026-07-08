package com.google.android.gms.internal.instantapps;

import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzs extends zza implements IInterface {
    zzs(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.instantapps.internal.IInstantAppsService");
    }

    public final void zzc(zzr zzrVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzrVar);
        zzb(40, parcelZza);
    }

    public final void zzd(zzr zzrVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzrVar);
        zzb(29, parcelZza);
    }

    public final void zze(zzr zzrVar, String str, com.google.android.gms.instantapps.zzk zzkVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzrVar);
        parcelZza.writeString(str);
        zzc.zzb(parcelZza, zzkVar);
        zzb(19, parcelZza);
    }
}
