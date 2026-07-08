package com.google.android.gms.internal.ads;

import android.content.Context;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhc implements zzgv {
    private final Context zza;
    private final zzgv zzb;

    public zzhc(Context context) {
        zzhe zzheVar = new zzhe();
        this.zza = context.getApplicationContext();
        this.zzb = zzheVar;
    }

    @Override // com.google.android.gms.internal.ads.zzgv
    public final /* bridge */ /* synthetic */ zzgw zza() {
        return new zzhd(this.zza, ((zzhe) this.zzb).zza());
    }
}
