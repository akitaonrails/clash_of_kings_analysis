package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgv extends zzmf<zzgv, zzgr> implements zzno {
    private static final zzgv zza;
    private int zze;
    private int zzf;

    static {
        zzgv zzgvVar = new zzgv();
        zza = zzgvVar;
        zzmf.zzH(zzgv.class, zzgvVar);
    }

    private zzgv() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဌ\u0000", new Object[]{"zze", "zzf", zzgu.zzc()});
        }
        if (i2 == 3) {
            return new zzgv();
        }
        zzgq zzgqVar = null;
        if (i2 == 4) {
            return new zzgr(zzgqVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
