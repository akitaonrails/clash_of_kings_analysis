package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzoh extends zzqm implements zzrv {
    private static final zzoh zzb;
    private int zzd;
    private zzmm zze;
    private int zzf;
    private int zzg;
    private int zzh;
    private int zzi;
    private long zzj;
    private zzqu zzk = zzA();

    static {
        zzoh zzohVar = new zzoh();
        zzb = zzohVar;
        zzqm.zzH(zzoh.class, zzohVar);
    }

    private zzoh() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0007\u0000\u0001\u0001\u0007\u0007\u0000\u0001\u0000\u0001ဉ\u0000\u0002ဌ\u0001\u0003ဌ\u0002\u0004ဌ\u0003\u0005ဌ\u0004\u0006ဂ\u0005\u0007\u001b", new Object[]{"zzd", "zze", "zzf", zzjq.zza(), "zzg", zzjn.zza(), "zzh", zzho.zza(), "zzi", zzgk.zza(), "zzj", "zzk", zzmm.class});
        }
        if (i2 == 3) {
            return new zzoh();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzog(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
