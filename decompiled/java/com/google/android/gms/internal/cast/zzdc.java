package com.google.android.gms.internal.cast;

import android.os.RemoteException;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdc extends zzdh {
    final /* synthetic */ zzdi zza;
    final /* synthetic */ zzdd zzb;

    zzdc(zzdd zzddVar, zzdi zzdiVar) {
        this.zzb = zzddVar;
        this.zza = zzdiVar;
    }

    @Override // com.google.android.gms.internal.cast.zzdi
    public final void zzb(int i) throws RemoteException {
        zzdd.zze.d("onRemoteDisplayEnded", new Object[0]);
        zzdi zzdiVar = this.zza;
        if (zzdiVar != null) {
            zzdiVar.zzb(i);
        }
        zzdd zzddVar = this.zzb;
        if (zzddVar.zzf != null) {
            zzddVar.zzf.onRemoteDisplayEnded(new Status(i));
        }
    }
}
