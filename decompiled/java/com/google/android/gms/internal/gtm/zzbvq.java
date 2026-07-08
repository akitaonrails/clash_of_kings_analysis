package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbvq extends zzbff implements zzbgt {
    private static final zzbvq zza;
    private int zzb;
    private String zzf = "";
    private String zzg = "";
    private String zzh = "";
    private String zzi = "";
    private String zzj = "";

    static {
        zzbvq zzbvqVar = new zzbvq();
        zza = zzbvqVar;
        zzbff.zzan(zzbvq.class, zzbvqVar);
    }

    private zzbvq() {
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0005\u0000\u0001\u0001\u0005\u0005\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဈ\u0002\u0003ဈ\u0001\u0004ဈ\u0003\u0005ဈ\u0004", new Object[]{"zzb", "zzf", "zzh", "zzg", "zzi", "zzj"});
        }
        if (i2 == 3) {
            return new zzbvq();
        }
        zzbte zzbteVar = null;
        if (i2 == 4) {
            return new zzbvp(zzbteVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
