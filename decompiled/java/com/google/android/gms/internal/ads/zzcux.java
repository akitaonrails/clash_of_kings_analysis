package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcux implements zzhhd {
    private final zzcum zza;
    private final zzhhu zzb;
    private final zzhhu zzc;

    public zzcux(zzcum zzcumVar, zzhhu zzhhuVar, zzhhu zzhhuVar2) {
        this.zza = zzcumVar;
        this.zzb = zzhhuVar;
        this.zzc = zzhhuVar2;
    }

    @Override // com.google.android.gms.internal.ads.zzhhu
    /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
    public final zzccd zzb() {
        return new zzccd(((zzclm) this.zzb).zza(), ((zzdao) this.zzc).zza().zzf);
    }
}
