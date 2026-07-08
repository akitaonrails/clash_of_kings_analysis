package com.google.android.gms.internal.contextmanager;

import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcs extends zza implements IInterface {
    zzcs(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.contextmanager.internal.IContextManagerService");
    }

    public final void zzc(zzcr zzcrVar, String str, String str2, String str3, zzao zzaoVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzcrVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeString(str3);
        zzc.zzb(parcelZza, zzaoVar);
        zzb(15, parcelZza);
    }

    public final void zzd(zzcr zzcrVar, String str, String str2, String str3, zzbm zzbmVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzcrVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeString(str3);
        zzc.zzb(parcelZza, zzbmVar);
        zzb(16, parcelZza);
    }

    public final void zze(zzcr zzcrVar, String str, String str2, String str3, zzbs zzbsVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzc(parcelZza, zzcrVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeString(str3);
        zzc.zzb(parcelZza, zzbsVar);
        zzb(13, parcelZza);
    }
}
