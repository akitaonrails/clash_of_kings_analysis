package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmx extends zzqm implements zzrv {
    private static final zzmx zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private zzqr zzg = zzy();
    private zzqr zzh = zzy();
    private zzqu zzi = zzqm.zzA();
    private zzqu zzj = zzqm.zzA();
    private int zzk;

    static {
        zzmx zzmxVar = new zzmx();
        zzb = zzmxVar;
        zzqm.zzH(zzmx.class, zzmxVar);
    }

    private zzmx() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0007\u0000\u0001\u0001\u0007\u0007\u0000\u0004\u0000\u0001င\u0000\u0002ဌ\u0001\u0003\u0016\u0004\u0016\u0005\u001a\u0006\u001a\u0007ဌ\u0002", new Object[]{"zzd", "zze", "zzf", zzia.zza(), "zzg", "zzh", "zzi", "zzj", "zzk", zzho.zza()});
        }
        if (i2 == 3) {
            return new zzmx();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmw(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
