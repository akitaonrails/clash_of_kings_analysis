package com.google.android.gms.internal.ads;

import android.os.Handler;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzyt {
    private final Handler zza;
    private final zzyv zzb;
    private boolean zzc;

    public zzyt(Handler handler, zzyv zzyvVar) {
        this.zza = handler;
        this.zzb = zzyvVar;
    }

    public final void zzc() {
        this.zzc = true;
    }
}
