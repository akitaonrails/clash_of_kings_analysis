package com.google.android.gms.internal.ads;

import android.content.Context;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdaj implements zzhhd {
    private final zzdah zza;
    private final zzhhu zzb;

    public zzdaj(zzdah zzdahVar, zzhhu zzhhuVar) {
        this.zza = zzdahVar;
        this.zzb = zzhhuVar;
    }

    @Override // com.google.android.gms.internal.ads.zzhhu
    public final /* bridge */ /* synthetic */ Object zzb() {
        Context contextZza = this.zza.zza(((zzclm) this.zzb).zza());
        zzhhl.zzb(contextZza);
        return contextZza;
    }
}
