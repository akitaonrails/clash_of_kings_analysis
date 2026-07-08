package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbdv extends zzgzu implements zzhbf {
    private static final zzbdv zzb;
    private int zzd;
    private int zze;
    private zzben zzf;

    static {
        zzbdv zzbdvVar = new zzbdv();
        zzb = zzbdvVar;
        zzgzu.zzaU(zzbdv.class, zzbdvVar);
    }

    private zzbdv() {
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001᠌\u0000\u0002ဉ\u0001", new Object[]{"zzd", "zze", zzbdc.zza, "zzf"});
        }
        if (i2 == 3) {
            return new zzbdv();
        }
        zzbbw zzbbwVar = null;
        if (i2 == 4) {
            return new zzbdu(zzbbwVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
