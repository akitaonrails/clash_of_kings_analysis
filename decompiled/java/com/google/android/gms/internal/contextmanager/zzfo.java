package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfo extends zzmf<zzfo, zzfk> implements zzno {
    private static final zzml<Integer, zzjy> zza = new zzfi();
    private static final zzml<Integer, zzkb> zze = new zzfj();
    private static final zzfo zzf;
    private int zzg;
    private int zzh;
    private long zzi;
    private zzmk zzj = zzC();
    private zzmk zzk = zzC();

    static {
        zzfo zzfoVar = new zzfo();
        zzf = zzfoVar;
        zzmf.zzH(zzfo.class, zzfoVar);
    }

    private zzfo() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zzf, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0002\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003\u001e\u0004\u001e", new Object[]{"zzg", "zzh", zzfn.zzc(), "zzi", "zzj", zzjy.zzc(), "zzk", zzkb.zzc()});
        }
        if (i2 == 3) {
            return new zzfo();
        }
        zzfi zzfiVar = null;
        if (i2 == 4) {
            return new zzfk(zzfiVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzf;
    }
}
