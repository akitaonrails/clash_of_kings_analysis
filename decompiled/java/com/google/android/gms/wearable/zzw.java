package com.google.android.gms.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzw implements Runnable {
    final /* synthetic */ com.google.android.gms.wearable.internal.zzl zza;
    final /* synthetic */ zzaa zzb;

    zzw(zzaa zzaaVar, com.google.android.gms.wearable.internal.zzl zzlVar) {
        this.zzb = zzaaVar;
        this.zza = zzlVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.zzb.zza.onNotificationReceived(this.zza);
    }
}
