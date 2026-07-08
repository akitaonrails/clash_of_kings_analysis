package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhn extends zzmf<zzhn, zzhj> implements zzno {
    private static final zzhn zza;
    private int zze;
    private int zzf;
    private long zzg;
    private long zzh;

    static {
        zzhn zzhnVar = new zzhn();
        zza = zzhnVar;
        zzmf.zzH(zzhn.class, zzhnVar);
    }

    private zzhn() {
    }

    public static zzhj zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzhn zzhnVar, zzhm zzhmVar) {
        zzhnVar.zzf = zzhmVar.zza();
        zzhnVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzhn zzhnVar, long j) {
        zzhnVar.zze |= 2;
        zzhnVar.zzg = j;
    }

    static /* synthetic */ void zze(zzhn zzhnVar, long j) {
        zzhnVar.zze |= 4;
        zzhnVar.zzh = j;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0004\u0003\u0000\u0000\u0000\u0001ဌ\u0000\u0003ဂ\u0001\u0004ဂ\u0002", new Object[]{"zze", "zzf", zzhm.zzc(), "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzhn();
        }
        zzhi zzhiVar = null;
        if (i2 == 4) {
            return new zzhj(zzhiVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
