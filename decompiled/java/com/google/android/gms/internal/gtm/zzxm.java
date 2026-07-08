package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzxm extends zzbff implements zzbgt {
    private static final zzxm zza;
    private int zzb;
    private int zzf;
    private zzxs zzg;

    static {
        zzxm zzxmVar = new zzxm();
        zza = zzxmVar;
        zzbff.zzan(zzxm.class, zzxmVar);
    }

    private zzxm() {
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဉ\u0001", new Object[]{"zzb", "zzf", zzbki.zzb(), "zzg"});
        }
        if (i2 == 3) {
            return new zzxm();
        }
        zzxk zzxkVar = null;
        if (i2 == 4) {
            return new zzxl(zzxkVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
