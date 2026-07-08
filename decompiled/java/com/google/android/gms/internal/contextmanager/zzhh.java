package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhh extends zzmf<zzhh, zzhg> implements zzno {
    private static final zzhh zza;
    private int zze;
    private String zzf = "";

    static {
        zzhh zzhhVar = new zzhh();
        zza = zzhhVar;
        zzmf.zzH(zzhh.class, zzhhVar);
    }

    private zzhh() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဈ\u0000", new Object[]{"zze", "zzf"});
        }
        if (i2 == 3) {
            return new zzhh();
        }
        zzhf zzhfVar = null;
        if (i2 == 4) {
            return new zzhg(zzhfVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
