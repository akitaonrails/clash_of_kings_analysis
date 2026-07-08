package com.google.android.gms.wearable;

import com.google.android.gms.wearable.internal.zzfx;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzr implements Runnable {
    final /* synthetic */ zzfx zza;
    final /* synthetic */ zzaa zzb;

    zzr(zzaa zzaaVar, zzfx zzfxVar) {
        this.zzb = zzaaVar;
        this.zza = zzfxVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.zzb.zza.onMessageReceived(this.zza);
    }
}
