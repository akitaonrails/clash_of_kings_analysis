package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlo extends zzqm implements zzrv {
    private static final zzlo zzb;
    private int zzd;
    private int zze;
    private boolean zzf;
    private int zzg;
    private boolean zzh;
    private zzqu zzi = zzA();
    private zzqu zzj = zzA();
    private String zzk = "";

    static {
        zzlo zzloVar = new zzlo();
        zzb = zzloVar;
        zzqm.zzH(zzlo.class, zzloVar);
    }

    private zzlo() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0007\u0000\u0001\u0001\t\u0007\u0000\u0002\u0000\u0001ဌ\u0000\u0002ဇ\u0001\u0003ဌ\u0002\u0004ဇ\u0003\u0007\u001b\b\u001b\tဈ\u0004", new Object[]{"zzd", "zze", zzfy.zza(), "zzf", "zzg", zzho.zza(), "zzh", "zzi", zznx.class, "zzj", zznx.class, "zzk"});
        }
        if (i2 == 3) {
            return new zzlo();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzln(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
