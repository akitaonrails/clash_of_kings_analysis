package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzefk implements zzdhv {
    private final String zzc;
    private final zzflw zzd;
    private boolean zza = false;
    private boolean zzb = false;
    private final com.google.android.gms.ads.internal.util.zzg zze = com.google.android.gms.ads.internal.zzt.zzo().zzi();

    public zzefk(String str, zzflw zzflwVar) {
        this.zzc = str;
        this.zzd = zzflwVar;
    }

    private final zzflv zzg(String str) {
        String str2 = this.zze.zzQ() ? "" : this.zzc;
        zzflv zzflvVarZzb = zzflv.zzb(str);
        zzflvVarZzb.zza("tms", Long.toString(com.google.android.gms.ads.internal.zzt.zzB().elapsedRealtime(), 10));
        zzflvVarZzb.zza("tid", str2);
        return zzflvVarZzb;
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final void zza(String str) {
        zzflv zzflvVarZzg = zzg("aaia");
        zzflvVarZzg.zza("aair", "MalformedJson");
        this.zzd.zzb(zzflvVarZzg);
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final void zzb(String str, String str2) {
        zzflv zzflvVarZzg = zzg("adapter_init_finished");
        zzflvVarZzg.zza("ancn", str);
        zzflvVarZzg.zza("rqe", str2);
        this.zzd.zzb(zzflvVarZzg);
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final void zzc(String str) {
        zzflv zzflvVarZzg = zzg("adapter_init_started");
        zzflvVarZzg.zza("ancn", str);
        this.zzd.zzb(zzflvVarZzg);
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final void zzd(String str) {
        zzflv zzflvVarZzg = zzg("adapter_init_finished");
        zzflvVarZzg.zza("ancn", str);
        this.zzd.zzb(zzflvVarZzg);
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final synchronized void zze() {
        if (this.zzb) {
            return;
        }
        this.zzd.zzb(zzg("init_finished"));
        this.zzb = true;
    }

    @Override // com.google.android.gms.internal.ads.zzdhv
    public final synchronized void zzf() {
        if (this.zza) {
            return;
        }
        this.zzd.zzb(zzg("init_started"));
        this.zza = true;
    }
}
