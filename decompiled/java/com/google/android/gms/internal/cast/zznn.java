package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznn extends zzqm implements zzrv {
    private static final zznn zzb;
    private int zzd;
    private int zze;
    private long zzf;
    private int zzg;

    static {
        zznn zznnVar = new zznn();
        zzb = zznnVar;
        zzqm.zzH(zznn.class, zznnVar);
    }

    private zznn() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003ဌ\u0002", new Object[]{"zzd", "zze", zzip.zza(), "zzf", "zzg", zzgk.zza()});
        }
        if (i2 == 3) {
            return new zznn();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zznm(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
