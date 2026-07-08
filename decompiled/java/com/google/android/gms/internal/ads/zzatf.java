package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzatf extends zzgzu implements zzhbf {
    private static final zzatf zzb;
    private int zzd;
    private long zze;
    private int zzf;
    private boolean zzg;
    private zzgzz zzh = zzaJ();
    private long zzi;

    static {
        zzatf zzatfVar = new zzatf();
        zzb = zzatfVar;
        zzgzu.zzaU(zzatf.class, zzatfVar);
    }

    private zzatf() {
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0001\u0005\u0000\u0001\u0001\u0005\u0005\u0000\u0001\u0000\u0001ဂ\u0000\u0002င\u0001\u0003ဇ\u0002\u0004\u0016\u0005ဃ\u0003", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", "zzi"});
        }
        if (i2 == 3) {
            return new zzatf();
        }
        zzasf zzasfVar = null;
        if (i2 == 4) {
            return new zzate(zzasfVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
