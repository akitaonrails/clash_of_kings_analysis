package com.google.android.gms.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzx implements Runnable {
    final /* synthetic */ com.google.android.gms.wearable.internal.zzi zza;
    final /* synthetic */ zzaa zzb;

    zzx(zzaa zzaaVar, com.google.android.gms.wearable.internal.zzi zziVar) {
        this.zzb = zzaaVar;
        this.zza = zziVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.zzb.zza.onEntityUpdate(this.zza);
    }
}
