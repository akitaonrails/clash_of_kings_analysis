package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhe extends zzmf<zzhe, zzhd> implements zzno {
    private static final zzhe zza;

    static {
        zzhe zzheVar = new zzhe();
        zza = zzheVar;
        zzmf.zzH(zzhe.class, zzheVar);
    }

    private zzhe() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        zzhc zzhcVar = null;
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0000", null);
        }
        if (i2 == 3) {
            return new zzhe();
        }
        if (i2 == 4) {
            return new zzhd(zzhcVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
