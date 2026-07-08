package com.google.android.gms.internal.ads;

import android.content.Context;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzejh implements zzhhd {
    private final zzhhu zza;
    private final zzhhu zzb;

    public zzejh(zzhhu zzhhuVar, zzhhu zzhhuVar2) {
        this.zza = zzhhuVar;
        this.zzb = zzhhuVar2;
    }

    @Override // com.google.android.gms.internal.ads.zzhhu
    /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
    public final zzejg zzb() {
        return new zzejg((Context) this.zza.zzb(), (zzctt) this.zzb.zzb());
    }
}
