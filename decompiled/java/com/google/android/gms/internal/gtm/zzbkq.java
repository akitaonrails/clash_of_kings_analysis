package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbkq extends zzbff implements zzbgt {
    private static final zzbkq zza;
    private int zzb;
    private boolean zzf;
    private zzbks zzg;
    private boolean zzh;

    static {
        zzbkq zzbkqVar = new zzbkq();
        zza = zzbkqVar;
        zzbff.zzan(zzbkq.class, zzbkqVar);
    }

    private zzbkq() {
    }

    public static zzbkq zze() {
        return zza;
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဇ\u0000\u0002ဉ\u0001\u0003ဇ\u0002", new Object[]{"zzb", "zzf", "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzbkq();
        }
        zzbkm zzbkmVar = null;
        if (i2 == 4) {
            return new zzbkp(zzbkmVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
