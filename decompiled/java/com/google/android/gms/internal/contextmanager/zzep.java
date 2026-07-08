package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzep extends zzmf<zzep, zzeo> implements zzno {
    private static final zzep zza;
    private int zze;
    private int zzf;
    private int zzg;
    private int zzh;
    private int zzi;
    private int zzj;
    private int zzk;

    static {
        zzep zzepVar = new zzep();
        zza = zzepVar;
        zzmf.zzH(zzep.class, zzepVar);
    }

    private zzep() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001င\u0000\u0002င\u0001\u0003င\u0002\u0004င\u0003\u0005င\u0004\u0006င\u0005", new Object[]{"zze", "zzf", "zzg", "zzh", "zzi", "zzj", "zzk"});
        }
        if (i2 == 3) {
            return new zzep();
        }
        zzen zzenVar = null;
        if (i2 == 4) {
            return new zzeo(zzenVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
