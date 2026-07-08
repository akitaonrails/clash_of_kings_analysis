package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzil extends zzmf<zzil, zzih> implements zzno {
    private static final zzil zza;
    private int zze;
    private int zzf;
    private long zzg;
    private float zzh;
    private int zzi;

    static {
        zzil zzilVar = new zzil();
        zza = zzilVar;
        zzmf.zzH(zzil.class, zzilVar);
    }

    private zzil() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003ခ\u0002\u0004င\u0003", new Object[]{"zze", "zzf", zzik.zzc(), "zzg", "zzh", "zzi"});
        }
        if (i2 == 3) {
            return new zzil();
        }
        zzig zzigVar = null;
        if (i2 == 4) {
            return new zzih(zzigVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
