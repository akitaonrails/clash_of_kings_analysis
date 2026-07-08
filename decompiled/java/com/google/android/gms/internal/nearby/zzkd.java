package com.google.android.gms.internal.nearby;

import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.cast.CastStatusCodes;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzkd extends zza implements IInterface {
    zzkd(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.nearby.internal.connection.INearbyConnectionService");
    }

    public final void zzd(zzfj zzfjVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzfjVar);
        zzu(CastStatusCodes.MESSAGE_TOO_LARGE, parcelZza);
    }

    public final void zze(zzfn zzfnVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzfnVar);
        zzu(2012, parcelZza);
    }

    public final void zzf(zzfp zzfpVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzfpVar);
        zzu(2011, parcelZza);
    }

    public final void zzg(zzjl zzjlVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzjlVar);
        zzu(2009, parcelZza);
    }

    public final void zzh(zzmg zzmgVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmgVar);
        zzu(CastStatusCodes.MESSAGE_SEND_BUFFER_TOO_FULL, parcelZza);
    }

    public final void zzi(zzmk zzmkVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmkVar);
        zzu(CastStatusCodes.APPLICATION_NOT_RUNNING, parcelZza);
    }

    public final void zzj(zzmo zzmoVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmoVar);
        zzu(2008, parcelZza);
    }

    public final void zzk(zzms zzmsVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmsVar);
        zzu(2001, parcelZza);
    }

    public final void zzl(zzmw zzmwVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmwVar);
        zzu(CastStatusCodes.NOT_ALLOWED, parcelZza);
    }

    public final void zzm(zzmy zzmyVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzmyVar);
        zzu(2002, parcelZza);
    }

    public final void zzn(zzna zznaVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zznaVar);
        zzu(2010, parcelZza);
    }

    public final void zzo(zznc zzncVar) throws RemoteException {
        Parcel parcelZza = zza();
        zzc.zze(parcelZza, zzncVar);
        zzu(CastStatusCodes.APPLICATION_NOT_FOUND, parcelZza);
    }
}
