package com.google.android.gms.internal.ads;

import com.google.android.gms.common.util.Clock;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzemq {
    private zzemh zza;

    zzemq() {
    }

    private zzemq(zzemh zzemhVar) {
        this.zza = zzemhVar;
    }

    public static zzemq zzb(zzemh zzemhVar) {
        return new zzemq(zzemhVar);
    }

    public final zzemh zza(Clock clock, zzemj zzemjVar, zzeis zzeisVar, zzfny zzfnyVar) {
        zzemh zzemhVar = this.zza;
        return zzemhVar != null ? zzemhVar : new zzemh(clock, zzemjVar, zzeisVar, zzfnyVar);
    }
}
