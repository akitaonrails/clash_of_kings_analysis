package com.google.android.gms.internal.ads;

import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdvm implements zzfln {
    private final Map zza;
    private final zzbbp zzb;

    zzdvm(zzbbp zzbbpVar, Map map) {
        this.zza = map;
        this.zzb = zzbbpVar;
    }

    @Override // com.google.android.gms.internal.ads.zzfln
    public final void zzbL(zzflg zzflgVar, String str) {
    }

    @Override // com.google.android.gms.internal.ads.zzfln
    public final void zzbM(zzflg zzflgVar, String str, Throwable th) {
        if (this.zza.containsKey(zzflgVar)) {
            this.zzb.zzc(((zzdvl) this.zza.get(zzflgVar)).zzc);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzfln
    public final void zzbN(zzflg zzflgVar, String str) {
        if (this.zza.containsKey(zzflgVar)) {
            this.zzb.zzc(((zzdvl) this.zza.get(zzflgVar)).zza);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzfln
    public final void zzd(zzflg zzflgVar, String str) {
        if (this.zza.containsKey(zzflgVar)) {
            this.zzb.zzc(((zzdvl) this.zza.get(zzflgVar)).zzb);
        }
    }
}
