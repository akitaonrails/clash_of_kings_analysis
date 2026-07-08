package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzir extends zzmf<zzir, zzin> implements zzno {
    private static final zzir zza;
    private int zze;
    private int zzf;
    private float zzg;
    private float zzh;
    private int zzi;
    private int zzj;
    private int zzk;

    static {
        zzir zzirVar = new zzir();
        zza = zzirVar;
        zzmf.zzH(zzir.class, zzirVar);
    }

    private zzir() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001ဌ\u0000\u0002ခ\u0001\u0003ခ\u0002\u0004င\u0003\u0005င\u0004\u0006င\u0005", new Object[]{"zze", "zzf", zziq.zzc(), "zzg", "zzh", "zzi", "zzj", "zzk"});
        }
        if (i2 == 3) {
            return new zzir();
        }
        zzim zzimVar = null;
        if (i2 == 4) {
            return new zzin(zzimVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
