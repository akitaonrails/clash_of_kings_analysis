package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdo extends zzmf<zzdo, zzdk> implements zzno {
    private static final zzdo zza;
    private int zze;
    private int zzf;
    private long zzg;
    private zzmm<zzdj> zzh = zzD();

    static {
        zzdo zzdoVar = new zzdo();
        zza = zzdoVar;
        zzmf.zzH(zzdo.class, zzdoVar);
    }

    private zzdo() {
    }

    public static zzdk zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzdo zzdoVar, zzdn zzdnVar) {
        zzdoVar.zzf = zzdnVar.zza();
        zzdoVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzdo zzdoVar, long j) {
        zzdoVar.zze |= 2;
        zzdoVar.zzg = 3000L;
    }

    static /* synthetic */ void zze(zzdo zzdoVar, zzdj zzdjVar) {
        zzdjVar.getClass();
        zzmm<zzdj> zzmmVar = zzdoVar.zzh;
        if (!zzmmVar.zzc()) {
            zzdoVar.zzh = zzmf.zzE(zzmmVar);
        }
        zzdoVar.zzh.add(zzdjVar);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0004\u0003\u0000\u0001\u0000\u0001ဌ\u0000\u0003ဂ\u0001\u0004\u001b", new Object[]{"zze", "zzf", zzdn.zzc(), "zzg", "zzh", zzdj.class});
        }
        if (i2 == 3) {
            return new zzdo();
        }
        zzdh zzdhVar = null;
        if (i2 == 4) {
            return new zzdk(zzdhVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
