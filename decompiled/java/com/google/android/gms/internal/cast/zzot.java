package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzot extends zzqm implements zzrv {
    private static final zzot zzb;
    private int zzd;
    private int zze;
    private zzqu zzf = zzA();
    private zzqu zzg = zzA();
    private int zzh;

    static {
        zzot zzotVar = new zzot();
        zzb = zzotVar;
        zzqm.zzH(zzot.class, zzotVar);
    }

    private zzot() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0002\u0000\u0001ဌ\u0000\u0002\u001b\u0003\u001b\u0004င\u0001", new Object[]{"zzd", "zze", zzki.zza(), "zzf", zznx.class, "zzg", zznx.class, "zzh"});
        }
        if (i2 == 3) {
            return new zzot();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzos(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
