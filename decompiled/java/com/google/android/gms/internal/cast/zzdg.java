package com.google.android.gms.internal.cast;

import android.app.PendingIntent;
import android.os.Bundle;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdg extends zza implements IInterface {
    zzdg(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.cast.remote_display.ICastRemoteDisplayService");
    }

    public final void zze() throws RemoteException {
        zzd(3, zza());
    }

    public final void zzf(zzdf zzdfVar, int i) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzf(parcelZza, zzdfVar);
        parcelZza.writeInt(i);
        zzd(5, parcelZza);
    }

    public final void zzg(zzdf zzdfVar, zzdi zzdiVar, String str, String str2, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzf(parcelZza, zzdfVar);
        zzc.zzf(parcelZza, zzdiVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        zzc.zzd(parcelZza, bundle);
        zzd(7, parcelZza);
    }

    public final void zzh(zzdf zzdfVar, PendingIntent pendingIntent, String str, String str2, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzf(parcelZza, zzdfVar);
        zzc.zzd(parcelZza, pendingIntent);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        zzc.zzd(parcelZza, bundle);
        zzd(8, parcelZza);
    }

    public final void zzi(zzdf zzdfVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zzf(parcelZza, zzdfVar);
        zzd(6, parcelZza);
    }
}
