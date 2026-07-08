package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzly extends zzqm implements zzrv {
    private static final zzly zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private int zzg;
    private boolean zzh;
    private int zzi;

    static {
        zzly zzlyVar = new zzly();
        zzb = zzlyVar;
        zzqm.zzH(zzly.class, zzlyVar);
    }

    private zzly() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0005\u0000\u0001\u0001\u0005\u0005\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဌ\u0001\u0003ဌ\u0002\u0004ဇ\u0003\u0005င\u0004", new Object[]{"zzd", "zze", zzjk.zza(), "zzf", zzje.zza(), "zzg", zzjh.zza(), "zzh", "zzi"});
        }
        if (i2 == 3) {
            return new zzly();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlx(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
