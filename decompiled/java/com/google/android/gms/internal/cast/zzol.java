package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzol extends zzqm implements zzrv {
    private static final zzol zzb;
    private int zzd;
    private zzlm zze;

    static {
        zzol zzolVar = new zzol();
        zzb = zzolVar;
        zzqm.zzH(zzol.class, zzolVar);
    }

    private zzol() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဉ\u0000", new Object[]{"zzd", "zze"});
        }
        if (i2 == 3) {
            return new zzol();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzok(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
