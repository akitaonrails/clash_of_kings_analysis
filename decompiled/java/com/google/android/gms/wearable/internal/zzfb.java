package com.google.android.gms.wearable.internal;

import android.net.Uri;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.ParcelFileDescriptor;
import android.os.RemoteException;
import com.google.android.gms.wearable.Asset;
import com.google.android.gms.wearable.MessageOptions;
import com.google.android.gms.wearable.PutDataRequest;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
public final class zzfb extends com.google.android.gms.internal.wearable.zza implements IInterface {
    zzfb(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.wearable.internal.IWearableService");
    }

    public final void zzA(zzex zzexVar, String str, String str2, byte[] bArr, MessageOptions messageOptions) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeByteArray(bArr);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, messageOptions);
        zzJ(59, parcelZza);
    }

    public final void zzB(zzex zzexVar, String str, String str2, byte[] bArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeByteArray(bArr);
        zzJ(58, parcelZza);
    }

    public final void zzC(zzex zzexVar, String str, ParcelFileDescriptor parcelFileDescriptor) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, parcelFileDescriptor);
        zzJ(38, parcelZza);
    }

    public final void zzd(zzex zzexVar, zzd zzdVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, zzdVar);
        zzJ(16, parcelZza);
    }

    public final void zze(zzex zzexVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        zzJ(46, parcelZza);
    }

    public final void zzf(zzex zzexVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        zzJ(32, parcelZza);
    }

    public final void zzg(zzex zzexVar, String str, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        zzJ(33, parcelZza);
    }

    public final void zzh(zzex zzexVar, Uri uri, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, uri);
        parcelZza.writeInt(i);
        zzJ(41, parcelZza);
    }

    public final void zzi(zzex zzexVar, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeInt(i);
        zzJ(43, parcelZza);
    }

    public final void zzj(zzex zzexVar, String str, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        zzJ(42, parcelZza);
    }

    public final void zzk(zzex zzexVar, zzeu zzeuVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzeuVar);
        parcelZza.writeString(str);
        zzJ(34, parcelZza);
    }

    public final void zzl(zzex zzexVar, zzeu zzeuVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzeuVar);
        parcelZza.writeString(str);
        zzJ(35, parcelZza);
    }

    public final void zzm(zzex zzexVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        zzJ(63, parcelZza);
    }

    public final void zzn(zzex zzexVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        zzJ(15, parcelZza);
    }

    public final void zzo(zzex zzexVar, Uri uri) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, uri);
        zzJ(7, parcelZza);
    }

    public final void zzp(zzex zzexVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        zzJ(8, parcelZza);
    }

    public final void zzq(zzex zzexVar, Uri uri, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, uri);
        parcelZza.writeInt(i);
        zzJ(40, parcelZza);
    }

    public final void zzr(zzex zzexVar, Asset asset) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, asset);
        zzJ(13, parcelZza);
    }

    public final void zzs(zzex zzexVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        zzJ(14, parcelZza);
    }

    public final void zzt(zzex zzexVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        zzJ(67, parcelZza);
    }

    public final void zzu(zzex zzexVar, String str, String str2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        zzJ(31, parcelZza);
    }

    public final void zzv(zzex zzexVar, PutDataRequest putDataRequest) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, putDataRequest);
        zzJ(6, parcelZza);
    }

    public final void zzw(zzex zzexVar, String str, ParcelFileDescriptor parcelFileDescriptor, long j, long j2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, parcelFileDescriptor);
        parcelZza.writeLong(j);
        parcelZza.writeLong(j2);
        zzJ(39, parcelZza);
    }

    public final void zzx(zzex zzexVar, zzgw zzgwVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        com.google.android.gms.internal.wearable.zzc.zzd(parcelZza, zzgwVar);
        zzJ(17, parcelZza);
    }

    public final void zzy(zzex zzexVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        zzJ(47, parcelZza);
    }

    public final void zzz(zzex zzexVar, String str, String str2, byte[] bArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.wearable.zzc.zze(parcelZza, zzexVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeByteArray(bArr);
        zzJ(12, parcelZza);
    }
}
