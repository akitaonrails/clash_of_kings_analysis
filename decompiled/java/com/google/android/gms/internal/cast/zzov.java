package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzov extends zzqm implements zzrv {
    private static final zzov zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private zzqu zzg = zzA();
    private zzqu zzh = zzA();
    private int zzi;

    static {
        zzov zzovVar = new zzov();
        zzb = zzovVar;
        zzqm.zzH(zzov.class, zzovVar);
    }

    private zzov() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0005\u0000\u0001\u0001\u0005\u0005\u0000\u0002\u0000\u0001ဌ\u0000\u0002ဌ\u0001\u0003\u001b\u0004\u001b\u0005ဌ\u0002", new Object[]{"zzd", "zze", zzkl.zza(), "zzf", zzko.zza(), "zzg", zzmm.class, "zzh", zzmm.class, "zzi", zzho.zza()});
        }
        if (i2 == 3) {
            return new zzov();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzou(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
