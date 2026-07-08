package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgtu extends zzgzu implements zzhbf {
    private static final zzgtu zzb;
    private static volatile zzhbl zzd;
    private int zze;
    private zzgyl zzf = zzgyl.zzb;

    static {
        zzgtu zzgtuVar = new zzgtu();
        zzb = zzgtuVar;
        zzgzu.zzaU(zzgtu.class, zzgtuVar);
    }

    private zzgtu() {
    }

    public static zzgtt zzc() {
        return (zzgtt) zzb.zzaA();
    }

    public static zzgtu zze(zzgyl zzgylVar, zzgzf zzgzfVar) throws zzhag {
        return (zzgtu) zzgzu.zzaG(zzb, zzgylVar, zzgzfVar);
    }

    public static zzhbl zzg() {
        return (zzhbl) zzb.zzb(7, null, null);
    }

    public final int zza() {
        return this.zze;
    }

    public final zzgyl zzf() {
        return this.zzf;
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0000\u0002\u0000\u0000\u0001\u0003\u0002\u0000\u0000\u0000\u0001\u000b\u0003\n", new Object[]{"zze", "zzf"});
        }
        if (i2 == 3) {
            return new zzgtu();
        }
        zzgts zzgtsVar = null;
        if (i2 == 4) {
            return new zzgtt(zzgtsVar);
        }
        if (i2 == 5) {
            return zzb;
        }
        if (i2 != 6) {
            return null;
        }
        zzhbl zzgzqVar = zzd;
        if (zzgzqVar == null) {
            synchronized (zzgtu.class) {
                zzgzqVar = zzd;
                if (zzgzqVar == null) {
                    zzgzqVar = new zzgzq(zzb);
                    zzd = zzgzqVar;
                }
            }
        }
        return zzgzqVar;
    }
}
