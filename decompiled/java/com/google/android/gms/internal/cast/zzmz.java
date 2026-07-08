package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmz extends zzqm implements zzrv {
    private static final zzmz zzb;
    private int zzd;
    private int zze;

    static {
        zzmz zzmzVar = new zzmz();
        zzb = zzmzVar;
        zzqm.zzH(zzmz.class, zzmzVar);
    }

    private zzmz() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001ဌ\u0000", new Object[]{"zzd", "zze", zzia.zza()});
        }
        if (i2 == 3) {
            return new zzmz();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmy(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
