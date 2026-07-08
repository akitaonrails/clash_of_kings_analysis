package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznb extends zzqm implements zzrv {
    private static final zznb zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private int zzg;

    static {
        zznb zznbVar = new zznb();
        zzb = zznbVar;
        zzqm.zzH(zznb.class, zznbVar);
    }

    private zznb() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002င\u0001\u0003င\u0002", new Object[]{"zzd", "zze", zzia.zza(), "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zznb();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzna(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
