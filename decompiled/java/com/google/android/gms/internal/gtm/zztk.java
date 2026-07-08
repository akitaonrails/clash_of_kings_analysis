package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zztk extends zzbff implements zzbgt {
    private static final zztk zza;
    private int zzb;
    private int zzf = 1;
    private int zzg;

    static {
        zztk zztkVar = new zztk();
        zza = zztkVar;
        zzbff.zzan(zztk.class, zztkVar);
    }

    private zztk() {
    }

    public static zztk zzc() {
        return zza;
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001င\u0000\u0002င\u0001", new Object[]{"zzb", "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zztk();
        }
        zzte zzteVar = null;
        if (i2 == 4) {
            return new zztj(zzteVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
