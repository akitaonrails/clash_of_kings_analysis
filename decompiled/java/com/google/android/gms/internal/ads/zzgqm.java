package com.google.android.gms.internal.ads;

import javax.annotation.Nullable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgqm extends zzgqz {
    private final zzgqx zza;
    private final zzgxr zzb;
    private final zzgxq zzc;

    @Nullable
    private final Integer zzd;

    /* synthetic */ zzgqm(zzgqx zzgqxVar, zzgxr zzgxrVar, zzgxq zzgxqVar, Integer num, zzgql zzgqlVar) {
        this.zza = zzgqxVar;
        this.zzb = zzgxrVar;
        this.zzc = zzgxqVar;
        this.zzd = num;
    }

    public static zzgqk zza() {
        return new zzgqk(null);
    }

    @Override // com.google.android.gms.internal.ads.zzgqz
    public final /* synthetic */ zzgra zzb() {
        return this.zza;
    }

    @Override // com.google.android.gms.internal.ads.zzgqz
    public final zzgxq zzc() {
        return this.zzc;
    }

    public final zzgqx zzd() {
        return this.zza;
    }

    public final zzgxr zze() {
        return this.zzb;
    }

    @Nullable
    public final Integer zzf() {
        return this.zzd;
    }
}
