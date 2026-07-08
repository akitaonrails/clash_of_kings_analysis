package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbmu extends zzbff implements zzbgt {
    private static final zzbmu zza;
    private int zzb;
    private int zzf;
    private int zzg = 1;
    private int zzh;

    static {
        zzbmu zzbmuVar = new zzbmu();
        zza = zzbmuVar;
        zzbff.zzan(zzbmu.class, zzbmuVar);
    }

    private zzbmu() {
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဌ\u0001\u0003ဌ\u0002", new Object[]{"zzb", "zzf", zzbqw.zzb(), "zzg", zzbqt.zzb(), "zzh", zzbmx.zzb()});
        }
        if (i2 == 3) {
            return new zzbmu();
        }
        zzbmo zzbmoVar = null;
        if (i2 == 4) {
            return new zzbmt(zzbmoVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
