package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgp extends zzmf<zzgp, zzgo> implements zzno {
    private static final zzgp zza;
    private int zze;
    private int zzf;
    private long zzg;

    static {
        zzgp zzgpVar = new zzgp();
        zza = zzgpVar;
        zzmf.zzH(zzgp.class, zzgpVar);
    }

    private zzgp() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001င\u0000\u0002ဂ\u0001", new Object[]{"zze", "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zzgp();
        }
        zzgn zzgnVar = null;
        if (i2 == 4) {
            return new zzgo(zzgnVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
