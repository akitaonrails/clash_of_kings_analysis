package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzoj extends zzqm implements zzrv {
    private static final zzoj zzb;
    private int zzd;
    private String zze = "";
    private zzqu zzf = zzA();
    private zzqu zzg = zzA();
    private boolean zzh;

    static {
        zzoj zzojVar = new zzoj();
        zzb = zzojVar;
        zzqm.zzH(zzoj.class, zzojVar);
    }

    private zzoj() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0002\u0000\u0001ဈ\u0000\u0002\u001b\u0003\u001b\u0004ဇ\u0001", new Object[]{"zzd", "zze", "zzf", zznb.class, "zzg", zzmm.class, "zzh"});
        }
        if (i2 == 3) {
            return new zzoj();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzoi(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
