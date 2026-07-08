package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcmw implements zzeze {
    private final zzcnc zza;
    private zzeyt zzb;

    @Override // com.google.android.gms.internal.ads.zzeze
    public final /* synthetic */ zzeze zza(zzeyt zzeytVar) {
        this.zzb = zzeytVar;
        return this;
    }

    @Override // com.google.android.gms.internal.ads.zzeze
    public final zzezf zzb() {
        zzhhl.zzc(this.zzb, zzeyt.class);
        return new zzcmy(this.zza, this.zzb, null);
    }
}
