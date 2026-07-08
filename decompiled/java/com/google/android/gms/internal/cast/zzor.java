package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzor extends zzqm implements zzrv {
    private static final zzor zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private zzlm zzg;

    static {
        zzor zzorVar = new zzor();
        zzb = zzorVar;
        zzqm.zzH(zzor.class, zzorVar);
    }

    private zzor() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဋ\u0001\u0003ဉ\u0002", new Object[]{"zzd", "zze", zzkc.zza(), "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zzor();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzoq(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
