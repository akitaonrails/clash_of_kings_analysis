package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzop extends zzqm implements zzrv {
    private static final zzop zzb;
    private int zzd;
    private String zze = "";

    static {
        zzop zzopVar = new zzop();
        zzb = zzopVar;
        zzqm.zzH(zzop.class, zzopVar);
    }

    private zzop() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဈ\u0000", new Object[]{"zzd", "zze"});
        }
        if (i2 == 3) {
            return new zzop();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzoo(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
