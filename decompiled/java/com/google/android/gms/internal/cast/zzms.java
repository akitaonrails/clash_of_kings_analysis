package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzms extends zzqm implements zzrv {
    private static final zzms zzb;
    private int zzd;
    private boolean zze;
    private int zzf;
    private int zzg;
    private int zzh;
    private zznp zzi;
    private int zzj;

    static {
        zzms zzmsVar = new zzms();
        zzb = zzmsVar;
        zzqm.zzH(zzms.class, zzmsVar);
    }

    private zzms() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001ဇ\u0000\u0002ဌ\u0001\u0003ဌ\u0002\u0004ဌ\u0003\u0005ဉ\u0004\u0006ဌ\u0005", new Object[]{"zzd", "zze", "zzf", zzho.zza(), "zzg", zzhu.zza(), "zzh", zzgh.zza(), "zzi", "zzj", zzhr.zza()});
        }
        if (i2 == 3) {
            return new zzms();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmr(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
