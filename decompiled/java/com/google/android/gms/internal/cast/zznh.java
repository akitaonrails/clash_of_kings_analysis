package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zznh extends zzqm implements zzrv {
    private static final zznh zzb;
    private int zzd;
    private int zze;
    private int zzf;

    static {
        zznh zznhVar = new zznh();
        zzb = zznhVar;
        zzqm.zzH(zznh.class, zznhVar);
    }

    private zznh() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002င\u0001", new Object[]{"zzd", "zze", zzhl.zza(), "zzf"});
        }
        if (i2 == 3) {
            return new zznh();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzng(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
