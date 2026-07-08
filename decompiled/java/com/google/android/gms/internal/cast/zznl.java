package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznl extends zzqm implements zzrv {
    private static final zznl zzb;
    private int zzd;
    private String zze = "";
    private String zzf = "";

    static {
        zznl zznlVar = new zznl();
        zzb = zznlVar;
        zzqm.zzH(zznl.class, zznlVar);
    }

    private zznl() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဈ\u0001", new Object[]{"zzd", "zze", "zzf"});
        }
        if (i2 == 3) {
            return new zznl();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zznk(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
