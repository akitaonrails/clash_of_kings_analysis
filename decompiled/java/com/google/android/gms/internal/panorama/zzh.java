package com.google.android.gms.internal.panorama;

import android.net.Uri;
import android.os.Bundle;
import android.os.IBinder;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: loaded from: classes4.dex */
public final class zzh extends zza implements zzg {
    zzh(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.panorama.internal.IPanoramaService");
    }

    @Override // com.google.android.gms.internal.panorama.zzg
    public final void zza(zze zzeVar, Uri uri, Bundle bundle, boolean z) throws RemoteException {
        Parcel parcelObtainAndWriteInterfaceToken = obtainAndWriteInterfaceToken();
        zzc.zza(parcelObtainAndWriteInterfaceToken, zzeVar);
        zzc.zza(parcelObtainAndWriteInterfaceToken, uri);
        zzc.zza(parcelObtainAndWriteInterfaceToken, bundle);
        zzc.zza(parcelObtainAndWriteInterfaceToken, z);
        transactOneway(1, parcelObtainAndWriteInterfaceToken);
    }
}
