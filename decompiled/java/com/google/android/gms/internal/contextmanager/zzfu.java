package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfu extends zzmf<zzfu, zzfq> implements zzno {
    private static final zzfu zza;
    private int zze;
    private int zzf;

    static {
        zzfu zzfuVar = new zzfu();
        zza = zzfuVar;
        zzmf.zzH(zzfu.class, zzfuVar);
    }

    private zzfu() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဌ\u0000", new Object[]{"zze", "zzf", zzft.zzc()});
        }
        if (i2 == 3) {
            return new zzfu();
        }
        zzfp zzfpVar = null;
        if (i2 == 4) {
            return new zzfq(zzfpVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
