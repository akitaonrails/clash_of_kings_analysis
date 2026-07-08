package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdke implements zzhhd {
    private final zzdjr zza;
    private final zzhhu zzb;
    private final zzhhu zzc;

    public zzdke(zzdjr zzdjrVar, zzhhu zzhhuVar, zzhhu zzhhuVar2) {
        this.zza = zzdjrVar;
        this.zzb = zzhhuVar;
        this.zzc = zzhhuVar2;
    }

    @Override // com.google.android.gms.internal.ads.zzhhu
    /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
    public final zzccd zzb() {
        return new zzccd(((zzclm) this.zzb).zza(), ((zzdao) this.zzc).zza().zzf);
    }
}
