package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads-lite@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public class zzbhm {
    private final String zza;
    private final Object zzb;
    private final int zzc;

    protected zzbhm(String str, Object obj, int i) {
        this.zza = str;
        this.zzb = obj;
        this.zzc = i;
    }

    public static zzbhm zza(String str, double d) {
        return new zzbhm(str, Double.valueOf(d), 3);
    }

    public static zzbhm zzb(String str, long j) {
        return new zzbhm(str, Long.valueOf(j), 2);
    }

    public static zzbhm zzc(String str, String str2) {
        return new zzbhm(str, str2, 4);
    }

    public static zzbhm zzd(String str, boolean z) {
        return new zzbhm(str, Boolean.valueOf(z), 1);
    }

    public final Object zze() {
        zzbiq zzbiqVarZza = zzbis.zza();
        if (zzbiqVarZza != null) {
            int i = this.zzc - 1;
            return i != 0 ? i != 1 ? i != 2 ? zzbiqVarZza.zzd(this.zza, (String) this.zzb) : zzbiqVarZza.zzb(this.zza, ((Double) this.zzb).doubleValue()) : zzbiqVarZza.zzc(this.zza, ((Long) this.zzb).longValue()) : zzbiqVarZza.zza(this.zza, ((Boolean) this.zzb).booleanValue());
        }
        if (zzbis.zzb() != null) {
            zzbis.zzb().zza();
        }
        return this.zzb;
    }
}
