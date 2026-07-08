package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznd extends zzqm implements zzrv {
    private static final zznd zzb;
    private int zzd;
    private zzqu zze = zzA();
    private boolean zzf;
    private boolean zzg;
    private long zzh;

    static {
        zznd zzndVar = new zznd();
        zzb = zzndVar;
        zzqm.zzH(zznd.class, zzndVar);
    }

    private zznd() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0001\u0000\u0001\u001b\u0002ဇ\u0000\u0003ဇ\u0001\u0004ဂ\u0002", new Object[]{"zzd", "zze", zzmv.class, "zzf", "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zznd();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zznc(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
