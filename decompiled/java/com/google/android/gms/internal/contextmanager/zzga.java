package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzga extends zzmf<zzga, zzfw> implements zzno {
    private static final zzga zza;
    private int zze;
    private int zzf;
    private long zzg;
    private int zzh;

    static {
        zzga zzgaVar = new zzga();
        zza = zzgaVar;
        zzmf.zzH(zzga.class, zzgaVar);
    }

    private zzga() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003ဌ\u0002", new Object[]{"zze", "zzf", zzfz.zzc(), "zzg", "zzh", zzke.zzc()});
        }
        if (i2 == 3) {
            return new zzga();
        }
        zzfv zzfvVar = null;
        if (i2 == 4) {
            return new zzfw(zzfvVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
