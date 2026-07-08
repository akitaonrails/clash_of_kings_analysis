package com.google.android.gms.wearable;

import com.google.android.gms.wearable.internal.zzbf;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzy implements Runnable {
    final /* synthetic */ zzbf zza;
    final /* synthetic */ zzaa zzb;

    zzy(zzaa zzaaVar, zzbf zzbfVar) {
        this.zzb = zzaaVar;
        this.zza = zzbfVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.zza.zza(this.zzb.zza);
        this.zza.zza(this.zzb.zza.zzh);
    }
}
