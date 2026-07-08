package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgg extends zzmf<zzgg, zzgc> implements zzno {
    private static final zzgg zza;
    private int zze;
    private int zzf;
    private long zzg;
    private long zzj;
    private long zzm;
    private zzmk zzh = zzC();
    private zzmm<String> zzi = zzmf.zzD();
    private zzmm<String> zzk = zzmf.zzD();
    private String zzl = "";

    static {
        zzgg zzggVar = new zzgg();
        zza = zzggVar;
        zzmf.zzH(zzgg.class, zzggVar);
    }

    private zzgg() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\b\u0000\u0001\u0001\b\b\u0000\u0003\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003\u0016\u0004\u001a\u0005ဂ\u0002\u0006\u001a\u0007ဈ\u0003\bဂ\u0004", new Object[]{"zze", "zzf", zzgf.zzc(), "zzg", "zzh", "zzi", "zzj", "zzk", "zzl", "zzm"});
        }
        if (i2 == 3) {
            return new zzgg();
        }
        zzgb zzgbVar = null;
        if (i2 == 4) {
            return new zzgc(zzgbVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
