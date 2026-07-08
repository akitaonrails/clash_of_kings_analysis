package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzoy extends zzqm implements zzrv {
    private static final zzqs zzb = new zzow();
    private static final zzoy zzd;
    private int zze;
    private int zzf;
    private int zzg;
    private zzqr zzh = zzy();
    private int zzi;

    static {
        zzoy zzoyVar = new zzoy();
        zzd = zzoyVar;
        zzqm.zzH(zzoy.class, zzoyVar);
    }

    private zzoy() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzd, "\u0001\u0004\u0000\u0001\u0001\u0005\u0004\u0000\u0001\u0000\u0001ဌ\u0000\u0002ဌ\u0001\u0003\u001e\u0005ဌ\u0002", new Object[]{"zze", "zzf", zzku.zza(), "zzg", zzho.zza(), "zzh", zzkr.zza(), "zzi", zzgw.zza()});
        }
        if (i2 == 3) {
            return new zzoy();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzox(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzd;
    }
}
