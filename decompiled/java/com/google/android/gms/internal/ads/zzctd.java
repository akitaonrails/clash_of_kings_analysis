package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzctd implements zzhhd {
    private final zzhhu zza;
    private final zzhhu zzb;
    private final zzhhu zzc;

    public zzctd(zzhhu zzhhuVar, zzhhu zzhhuVar2, zzhhu zzhhuVar3) {
        this.zza = zzhhuVar;
        this.zzb = zzhhuVar2;
        this.zzc = zzhhuVar3;
    }

    @Override // com.google.android.gms.internal.ads.zzhhu
    public final /* bridge */ /* synthetic */ Object zzb() {
        zzaym zzaymVar = (zzaym) this.zza.zzb();
        zzbsg zzbsgVar = (zzbsg) this.zzb.zzb();
        zzgey zzgeyVarZza = zzfjz.zza();
        zzhhl.zzb(zzgeyVarZza);
        return new zzcsw(zzaymVar.zzc(), zzbsgVar, zzgeyVarZza);
    }
}
