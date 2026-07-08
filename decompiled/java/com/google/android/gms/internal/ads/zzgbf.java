package com.google.android.gms.internal.ads;

import java.util.Collection;
import java.util.Map;
import java.util.Set;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzgbf extends zzfyc {
    final transient zzfxu zza;

    zzgbf(Map map, zzfxu zzfxuVar) {
        super(map);
        this.zza = zzfxuVar;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Object, java.util.Collection] */
    @Override // com.google.android.gms.internal.ads.zzfyc, com.google.android.gms.internal.ads.zzfyt
    protected final /* bridge */ /* synthetic */ Collection zza() {
        return this.zza.zza();
    }

    @Override // com.google.android.gms.internal.ads.zzfyt, com.google.android.gms.internal.ads.zzfyw
    final Map zzj() {
        return zzk();
    }

    @Override // com.google.android.gms.internal.ads.zzfyt, com.google.android.gms.internal.ads.zzfyw
    final Set zzl() {
        return zzm();
    }
}
