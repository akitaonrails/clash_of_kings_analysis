package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlu extends zzqm implements zzrv {
    private static final zzlu zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private int zzg;
    private int zzh;

    static {
        zzlu zzluVar = new zzlu();
        zzb = zzluVar;
        zzqm.zzH(zzlu.class, zzluVar);
    }

    private zzlu() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0000\u0000\u0001ဋ\u0000\u0002ဋ\u0001\u0003ဌ\u0002\u0004င\u0003", new Object[]{"zzd", "zze", "zzf", "zzg", zzij.zza(), "zzh"});
        }
        if (i2 == 3) {
            return new zzlu();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlt(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
