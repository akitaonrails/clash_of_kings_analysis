package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzix extends zzmf<zzix, zzit> implements zzno {
    private static final zzix zza;
    private int zze;
    private int zzf;
    private String zzg = "";
    private String zzh = "";

    static {
        zzix zzixVar = new zzix();
        zza = zzixVar;
        zzmf.zzH(zzix.class, zzixVar);
    }

    private zzix() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဈ\u0001\u0003ဈ\u0002", new Object[]{"zze", "zzf", zziw.zzc(), "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzix();
        }
        zzis zzisVar = null;
        if (i2 == 4) {
            return new zzit(zzisVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
