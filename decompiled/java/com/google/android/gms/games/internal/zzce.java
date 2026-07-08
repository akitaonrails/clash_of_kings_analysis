package com.google.android.gms.games.internal;

import android.app.PendingIntent;
import android.content.Intent;
import android.os.Bundle;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.common.data.DataHolder;
import com.google.android.gms.drive.Contents;
import com.google.android.gms.fitness.FitnessStatusCodes;
import com.google.android.gms.games.GamesStatusCodes;
import com.google.android.gms.games.PlayerEntity;
import com.google.android.gms.games.snapshot.SnapshotMetadataChangeEntity;
import com.google.android.gms.location.places.PlacesStatusCodes;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class zzce extends com.google.android.gms.internal.games.zza implements IInterface {
    zzce(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.games.internal.IGamesService");
    }

    public final void zzA(zzcb zzcbVar, String str, String str2, int i, int i2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(null);
        parcelZza.writeString(str2);
        parcelZza.writeInt(i);
        parcelZza.writeInt(i2);
        zzc(8001, parcelZza);
    }

    public final void zzB(zzcb zzcbVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        zzc(21007, parcelZza);
    }

    public final void zzC(zzcb zzcbVar, String str, int i, IBinder iBinder, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        parcelZza.writeStrongBinder(iBinder);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        zzc(FitnessStatusCodes.INVALID_PERMISSION, parcelZza);
    }

    public final void zzD(String str, int i) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        zzc(12017, parcelZza);
    }

    public final void zzE(zzcb zzcbVar, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeInt(i);
        zzc(22016, parcelZza);
    }

    public final void zzF(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(GamesStatusCodes.STATUS_MULTIPLAYER_ERROR_NOT_TRUSTED_TESTER, parcelZza);
    }

    public final void zzG(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(8027, parcelZza);
    }

    public final void zzH(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(12016, parcelZza);
    }

    public final void zzI(zzcb zzcbVar, boolean z, String[] strArr) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        parcelZza.writeStringArray(strArr);
        zzc(12031, parcelZza);
    }

    public final void zzJ(zzcb zzcbVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        zzc(FitnessStatusCodes.ACCESS_BLOCKED, parcelZza);
    }

    public final void zzK(zzcb zzcbVar, int i, boolean z, boolean z2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeInt(i);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z2);
        zzc(FitnessStatusCodes.INCONSISTENT_PACKAGE_NAME, parcelZza);
    }

    public final void zzL(zzcb zzcbVar, String str, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(GamesStatusCodes.STATUS_MATCH_ERROR_INVALID_MATCH_RESULTS, parcelZza);
    }

    public final void zzM(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(GamesStatusCodes.STATUS_MATCH_ERROR_OUT_OF_DATE_VERSION, parcelZza);
    }

    public final void zzN(zzcb zzcbVar, Bundle bundle, int i, int i2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        parcelZza.writeInt(i);
        parcelZza.writeInt(i2);
        zzc(FitnessStatusCodes.INVALID_DATA_POINT, parcelZza);
    }

    public final void zzO(zzcb zzcbVar, String str, int i, int i2, int i3, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        parcelZza.writeInt(i2);
        parcelZza.writeInt(i3);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(FitnessStatusCodes.INVALID_SESSION_TIMESTAMPS, parcelZza);
    }

    public final void zzP(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(17001, parcelZza);
    }

    public final void zzQ(zzcb zzcbVar, String str, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(13006, parcelZza);
    }

    public final void zzR(zzcb zzcbVar, String str, int i, boolean z, boolean z2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z2);
        zzc(9020, parcelZza);
    }

    public final void zzS(zzcb zzcbVar, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(12002, parcelZza);
    }

    public final void zzT(zzcb zzcbVar, String str, int i, int i2, int i3, boolean z) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        parcelZza.writeInt(i2);
        parcelZza.writeInt(i3);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        zzc(FitnessStatusCodes.DATASET_TIMESTAMP_INCONSISTENT_WITH_UPDATE_TIME_RANGE, parcelZza);
    }

    public final void zzU(zzcb zzcbVar, String str, boolean z, int i) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        parcelZza.writeInt(i);
        zzc(15001, parcelZza);
    }

    public final void zzV(zzcb zzcbVar, long j) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeLong(j);
        zzc(22026, parcelZza);
    }

    public final void zzW(zzcd zzcdVar, long j) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcdVar);
        parcelZza.writeLong(j);
        zzc(15501, parcelZza);
    }

    public final void zzX(zzcb zzcbVar, String str, String str2, SnapshotMetadataChangeEntity snapshotMetadataChangeEntity, Contents contents) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, snapshotMetadataChangeEntity);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, contents);
        zzc(12033, parcelZza);
    }

    public final void zzY(zzcb zzcbVar, String str, IBinder iBinder, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeStrongBinder(iBinder);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        zzc(FitnessStatusCodes.DATA_TYPE_NOT_ALLOWED_FOR_API, parcelZza);
    }

    public final void zzZ(zzcb zzcbVar, String str, int i, IBinder iBinder, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        parcelZza.writeStrongBinder(iBinder);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        zzc(GamesStatusCodes.STATUS_PARTICIPANT_NOT_CONNECTED, parcelZza);
    }

    public final void zzaa(IBinder iBinder, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeStrongBinder(iBinder);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        zzc(FitnessStatusCodes.UNKNOWN_AUTH_ERROR, parcelZza);
    }

    public final void zzab(zzcb zzcbVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        zzc(FitnessStatusCodes.INCONSISTENT_DATA_TYPE, parcelZza);
    }

    public final void zzac(zzcb zzcbVar, String str, long j, String str2) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeLong(j);
        parcelZza.writeString(str2);
        zzc(GamesStatusCodes.STATUS_INVALID_REAL_TIME_ROOM_ID, parcelZza);
    }

    public final void zzad(zzcb zzcbVar, String str, IBinder iBinder, Bundle bundle) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        parcelZza.writeStrongBinder(iBinder);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, bundle);
        zzc(FitnessStatusCodes.REQUIRES_APP_WHITELISTING, parcelZza);
    }

    public final void zzae(long j) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeLong(j);
        zzc(22027, parcelZza);
    }

    public final boolean zzaf() throws RemoteException {
        Parcel parcelZzb = zzb(22030, zza());
        boolean zZzg = com.google.android.gms.internal.games.zzc.zzg(parcelZzb);
        parcelZzb.recycle();
        return zZzg;
    }

    public final int zzd() throws RemoteException {
        Parcel parcelZzb = zzb(12036, zza());
        int i = parcelZzb.readInt();
        parcelZzb.recycle();
        return i;
    }

    public final int zze() throws RemoteException {
        Parcel parcelZzb = zzb(12035, zza());
        int i = parcelZzb.readInt();
        parcelZzb.recycle();
        return i;
    }

    public final PendingIntent zzf() throws RemoteException {
        Parcel parcelZzb = zzb(25015, zza());
        PendingIntent pendingIntent = (PendingIntent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, PendingIntent.CREATOR);
        parcelZzb.recycle();
        return pendingIntent;
    }

    public final Intent zzg() throws RemoteException {
        Parcel parcelZzb = zzb(PlacesStatusCodes.RATE_LIMIT_EXCEEDED, zza());
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzh() throws RemoteException {
        Parcel parcelZzb = zzb(9003, zza());
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzi(PlayerEntity playerEntity) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, playerEntity);
        Parcel parcelZzb = zzb(15503, parcelZza);
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzj(String str, String str2, String str3) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeString(str);
        parcelZza.writeString(str2);
        parcelZza.writeString(str3);
        Parcel parcelZzb = zzb(25016, parcelZza);
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzk(String str, int i, int i2) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeString(str);
        parcelZza.writeInt(i);
        parcelZza.writeInt(i2);
        Parcel parcelZzb = zzb(18001, parcelZza);
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzl() throws RemoteException {
        Parcel parcelZzb = zzb(9010, zza());
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzm(String str, boolean z, boolean z2, int i) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeString(str);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z);
        com.google.android.gms.internal.games.zzc.zzc(parcelZza, z2);
        parcelZza.writeInt(i);
        Parcel parcelZzb = zzb(12001, parcelZza);
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzn() throws RemoteException {
        Parcel parcelZzb = zzb(9012, zza());
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final Intent zzo() throws RemoteException {
        Parcel parcelZzb = zzb(19002, zza());
        Intent intent = (Intent) com.google.android.gms.internal.games.zzc.zza(parcelZzb, Intent.CREATOR);
        parcelZzb.recycle();
        return intent;
    }

    public final DataHolder zzp() throws RemoteException {
        Parcel parcelZzb = zzb(5502, zza());
        DataHolder dataHolder = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcelZzb, DataHolder.CREATOR);
        parcelZzb.recycle();
        return dataHolder;
    }

    public final DataHolder zzq() throws RemoteException {
        Parcel parcelZzb = zzb(FitnessStatusCodes.UNSUPPORTED_ACCOUNT, zza());
        DataHolder dataHolder = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcelZzb, DataHolder.CREATOR);
        parcelZzb.recycle();
        return dataHolder;
    }

    public final String zzr() throws RemoteException {
        Parcel parcelZzb = zzb(FitnessStatusCodes.DATA_TYPE_NOT_FOUND, zza());
        String string = parcelZzb.readString();
        parcelZzb.recycle();
        return string;
    }

    public final String zzs() throws RemoteException {
        Parcel parcelZzb = zzb(FitnessStatusCodes.UNSUPPORTED_PLATFORM, zza());
        String string = parcelZzb.readString();
        parcelZzb.recycle();
        return string;
    }

    public final String zzt() throws RemoteException {
        Parcel parcelZzb = zzb(FitnessStatusCodes.AGGREGATION_NOT_SUPPORTED, zza());
        String string = parcelZzb.readString();
        parcelZzb.recycle();
        return string;
    }

    public final void zzu() throws RemoteException {
        zzc(FitnessStatusCodes.MISSING_BLE_PERMISSION, zza());
    }

    public final void zzv(long j) throws RemoteException {
        Parcel parcelZza = zza();
        parcelZza.writeLong(j);
        zzc(FitnessStatusCodes.CONFLICTING_DATA_TYPE, parcelZza);
    }

    public final void zzw(zzcb zzcbVar, String str, SnapshotMetadataChangeEntity snapshotMetadataChangeEntity, Contents contents) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, snapshotMetadataChangeEntity);
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, contents);
        zzc(12007, parcelZza);
    }

    public final void zzx(zzcb zzcbVar, String str) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        parcelZza.writeString(str);
        zzc(12020, parcelZza);
    }

    public final void zzy(Contents contents) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzd(parcelZza, contents);
        zzc(12019, parcelZza);
    }

    public final void zzz(zzcb zzcbVar) throws RemoteException {
        Parcel parcelZza = zza();
        com.google.android.gms.internal.games.zzc.zzf(parcelZza, zzcbVar);
        zzc(22028, parcelZza);
    }
}
