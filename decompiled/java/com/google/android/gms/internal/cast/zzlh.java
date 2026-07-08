package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlh extends zzqm implements zzrv {
    private static final zzqs zzb = new zzlf();
    private static final zzlh zzd;
    private int zze;
    private String zzf = "";
    private String zzg = "";
    private zzqr zzh = zzy();

    static {
        zzlh zzlhVar = new zzlh();
        zzd = zzlhVar;
        zzqm.zzH(zzlh.class, zzlhVar);
    }

    private zzlh() {
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzd, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0001\u0000\u0001ဈ\u0000\u0002ဈ\u0001\u0003\u001e", new Object[]{"zze", "zzf", "zzg", "zzh", zzkx.zzc()});
        }
        if (i2 == 3) {
            return new zzlh();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlg(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzd;
    }
}
