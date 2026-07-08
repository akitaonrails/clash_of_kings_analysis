package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzev extends zzmf<zzev, zzer> implements zzno {
    private static final zzev zza;
    private int zze;
    private int zzf;
    private String zzg = "";

    static {
        zzev zzevVar = new zzev();
        zza = zzevVar;
        zzmf.zzH(zzev.class, zzevVar);
    }

    private zzev() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဈ\u0001", new Object[]{"zze", "zzf", zzeu.zzc(), "zzg"});
        }
        if (i2 == 3) {
            return new zzev();
        }
        zzeq zzeqVar = null;
        if (i2 == 4) {
            return new zzer(zzeqVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
