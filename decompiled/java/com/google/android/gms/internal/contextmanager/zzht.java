package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzht extends zzmf<zzht, zzhp> implements zzno {
    private static final zzht zza;
    private int zze;
    private int zzf = 3;
    private long zzg;
    private long zzh;

    static {
        zzht zzhtVar = new zzht();
        zza = zzhtVar;
        zzmf.zzH(zzht.class, zzhtVar);
    }

    private zzht() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003ဂ\u0002", new Object[]{"zze", "zzf", zzhs.zzc(), "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzht();
        }
        zzho zzhoVar = null;
        if (i2 == 4) {
            return new zzhp(zzhoVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
