package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmq extends zzqm implements zzrv {
    private static final zzmq zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private int zzg;
    private zzqu zzh = zzA();

    static {
        zzmq zzmqVar = new zzmq();
        zzb = zzmqVar;
        zzqm.zzH(zzmq.class, zzmqVar);
    }

    private zzmq() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0001\u0000\u0001င\u0000\u0002င\u0001\u0003င\u0002\u0004\u001b", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", zzmp.class});
        }
        if (i2 == 3) {
            return new zzmq();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmn(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
