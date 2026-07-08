package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfv extends zzqm implements zzrv {
    private static final zzfv zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private int zzg;
    private int zzh;
    private zzfr zzi;
    private int zzj;

    static {
        zzfv zzfvVar = new zzfv();
        zzb = zzfvVar;
        zzqm.zzH(zzfv.class, zzfvVar);
    }

    private zzfv() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001င\u0000\u0002ဌ\u0001\u0003င\u0002\u0004င\u0003\u0005ဉ\u0004\u0006ဌ\u0005", new Object[]{"zzd", "zze", "zzf", zzfu.zza, "zzg", "zzh", "zzi", "zzj", zzft.zza});
        }
        if (i2 == 3) {
            return new zzfv();
        }
        zzfj zzfjVar = null;
        if (i2 == 4) {
            return new zzfs(zzfjVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
