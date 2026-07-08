package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznr extends zzqm implements zzrv {
    private static final zznr zzb;
    private int zzd;
    private long zze;
    private zzqt zzf = zzz();
    private zzqt zzg = zzz();

    static {
        zznr zznrVar = new zznr();
        zzb = zznrVar;
        zzqm.zzH(zznr.class, zznrVar);
    }

    private zznr() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0002\u0000\u0001စ\u0000\u0002\u0017\u0003\u0017", new Object[]{"zzd", "zze", "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zznr();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zznq(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
