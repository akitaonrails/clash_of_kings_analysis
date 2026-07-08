package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzawi extends zzbff implements zzbgt {
    private static final zzawi zza;
    private int zzb;
    private int zzf = 3;
    private int zzg;

    static {
        zzawi zzawiVar = new zzawi();
        zza = zzawiVar;
        zzbff.zzan(zzawi.class, zzawiVar);
    }

    private zzawi() {
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဌ\u0001", new Object[]{"zzb", "zzf", zzawh.zzc(), "zzg", zzawe.zzc()});
        }
        if (i2 == 3) {
            return new zzawi();
        }
        zzawa zzawaVar = null;
        if (i2 == 4) {
            return new zzawb(zzawaVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
