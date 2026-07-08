package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzod extends zzqm implements zzrv {
    private static final zzod zzb;
    private int zzd;
    private zzqu zze = zzA();
    private zzqu zzf = zzA();
    private zzol zzg;

    static {
        zzod zzodVar = new zzod();
        zzb = zzodVar;
        zzqm.zzH(zzod.class, zzodVar);
    }

    private zzod() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0002\u0000\u0001\u001b\u0002\u001b\u0003ဉ\u0000", new Object[]{"zzd", "zze", zzor.class, "zzf", zzmk.class, "zzg"});
        }
        if (i2 == 3) {
            return new zzod();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzoc(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
