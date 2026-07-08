package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmk extends zzqm implements zzrv {
    private static final zzmk zzb;
    private int zzd;
    private int zze;
    private int zzf;
    private zzlm zzg;

    static {
        zzmk zzmkVar = new zzmk();
        zzb = zzmkVar;
        zzqm.zzH(zzmk.class, zzmkVar);
    }

    private zzmk() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဋ\u0001\u0003ဉ\u0002", new Object[]{"zzd", "zze", zzhi.zza(), "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zzmk();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmj(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
