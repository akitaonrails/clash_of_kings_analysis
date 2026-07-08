package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzpa extends zzqm implements zzrv {
    private static final zzpa zzb;
    private int zzd;
    private String zze = "";
    private long zzf;
    private long zzg;
    private zzpc zzh;

    static {
        zzpa zzpaVar = new zzpa();
        zzb = zzpaVar;
        zzqm.zzH(zzpa.class, zzpaVar);
    }

    private zzpa() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဂ\u0001\u0003ဂ\u0002\u0004ဉ\u0003", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzpa();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzoz(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
