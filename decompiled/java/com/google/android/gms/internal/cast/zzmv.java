package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmv extends zzqm implements zzrv {
    private static final zzqs zzb = new zzmt();
    private static final zzmv zzd;
    private int zze;
    private boolean zzg;
    private boolean zzh;
    private zzoy zzi;
    private boolean zzj;
    private long zzl;
    private String zzf = "";
    private zzqr zzk = zzy();

    static {
        zzmv zzmvVar = new zzmv();
        zzd = zzmvVar;
        zzqm.zzH(zzmv.class, zzmvVar);
    }

    private zzmv() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzd, "\u0001\u0007\u0000\u0001\u0001\u0007\u0007\u0000\u0001\u0000\u0001ဈ\u0000\u0002ဇ\u0001\u0003ဉ\u0003\u0004ဇ\u0004\u0005,\u0006ဇ\u0002\u0007ဂ\u0005", new Object[]{"zze", "zzf", "zzg", "zzi", "zzj", "zzk", zzkr.zza(), "zzh", "zzl"});
        }
        if (i2 == 3) {
            return new zzmv();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmu(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzd;
    }
}
