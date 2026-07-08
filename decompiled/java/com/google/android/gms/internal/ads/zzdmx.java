package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdmx {
    private zzbjj zza;

    public zzdmx(zzdmj zzdmjVar) {
        this.zza = zzdmjVar;
    }

    public final synchronized zzbjj zza() {
        return this.zza;
    }

    public final synchronized void zzb(zzbjj zzbjjVar) {
        this.zza = zzbjjVar;
    }
}
