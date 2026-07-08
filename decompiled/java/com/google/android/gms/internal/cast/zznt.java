package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznt extends zzqm implements zzrv {
    private static final zznt zzb;
    private int zzd;
    private boolean zze;
    private boolean zzf;
    private boolean zzg;
    private boolean zzh;
    private int zzi;
    private int zzj;
    private boolean zzk;

    static {
        zznt zzntVar = new zznt();
        zzb = zzntVar;
        zzqm.zzH(zznt.class, zzntVar);
    }

    private zznt() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0007\u0000\u0001\u0001\u0007\u0007\u0000\u0000\u0000\u0001ဇ\u0000\u0002ဇ\u0001\u0003ဇ\u0002\u0004ဇ\u0003\u0005ဌ\u0004\u0006ဌ\u0005\u0007ဇ\u0006", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", "zzi", zziv.zza(), "zzj", zziv.zza(), "zzk"});
        }
        if (i2 == 3) {
            return new zznt();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzns(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
