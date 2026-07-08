package com.google.android.gms.internal.ads;

import javax.annotation.Nullable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgpq extends zzgqz {
    private final zzgpz zza;
    private final zzgxr zzb;
    private final zzgxq zzc;

    @Nullable
    private final Integer zzd;

    /* synthetic */ zzgpq(zzgpz zzgpzVar, zzgxr zzgxrVar, zzgxq zzgxqVar, Integer num, zzgpp zzgppVar) {
        this.zza = zzgpzVar;
        this.zzb = zzgxrVar;
        this.zzc = zzgxqVar;
        this.zzd = num;
    }

    public final zzgpz zza() {
        return this.zza;
    }

    @Override // com.google.android.gms.internal.ads.zzgqz
    public final /* synthetic */ zzgra zzb() {
        return this.zza;
    }

    @Override // com.google.android.gms.internal.ads.zzgqz
    public final zzgxq zzc() {
        return this.zzc;
    }

    public final zzgxr zzd() {
        return this.zzb;
    }

    @Nullable
    public final Integer zze() {
        return this.zzd;
    }
}
