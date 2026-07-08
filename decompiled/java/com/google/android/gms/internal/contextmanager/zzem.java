package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzem extends zzmf<zzem, zzel> implements zzno {
    private static final zzem zza;
    private int zze;
    private long zzf;
    private long zzg;
    private int zzh;
    private String zzi = "";
    private String zzj = "";

    static {
        zzem zzemVar = new zzem();
        zza = zzemVar;
        zzmf.zzH(zzem.class, zzemVar);
    }

    private zzem() {
    }

    public static zzem zzc() {
        return zza;
    }

    public final int zza() {
        return this.zzh;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0005\u0000\u0001\u0001\u0005\u0005\u0000\u0000\u0000\u0001ဂ\u0000\u0002ဂ\u0001\u0003င\u0002\u0004ဈ\u0003\u0005ဈ\u0004", new Object[]{"zze", "zzf", "zzg", "zzh", "zzi", "zzj"});
        }
        if (i2 == 3) {
            return new zzem();
        }
        zzek zzekVar = null;
        if (i2 == 4) {
            return new zzel(zzekVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
