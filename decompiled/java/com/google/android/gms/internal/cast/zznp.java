package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznp extends zzqm implements zzrv {
    private static final zznp zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private boolean zzg;
    private boolean zzh;
    private int zzi;
    private int zzj;

    static {
        zznp zznpVar = new zznp();
        zzb = zznpVar;
        zzqm.zzH(zznp.class, zznpVar);
    }

    private zznp() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001င\u0000\u0002ဌ\u0001\u0003ဇ\u0002\u0004ဇ\u0003\u0005ဌ\u0004\u0006ဆ\u0005", new Object[]{"zzd", "zze", "zzf", zzis.zza(), "zzg", "zzh", "zzi", zzhf.zza(), "zzj"});
        }
        if (i2 == 3) {
            return new zznp();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzno(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
