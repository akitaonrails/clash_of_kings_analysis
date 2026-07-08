package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhz extends zzmf<zzhz, zzhv> implements zzno {
    private static final zzhz zza;
    private int zze;
    private int zzf;
    private String zzg = "";
    private long zzh;
    private long zzi;
    private zzep zzj;
    private boolean zzk;

    static {
        zzhz zzhzVar = new zzhz();
        zza = zzhzVar;
        zzmf.zzH(zzhz.class, zzhzVar);
    }

    private zzhz() {
    }

    public static zzhv zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzhz zzhzVar, zzhy zzhyVar) {
        zzhzVar.zzf = zzhyVar.zza();
        zzhzVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzhz zzhzVar, boolean z) {
        zzhzVar.zze |= 32;
        zzhzVar.zzk = z;
    }

    static /* synthetic */ void zze(zzhz zzhzVar, String str) {
        str.getClass();
        zzhzVar.zze |= 2;
        zzhzVar.zzg = str;
    }

    static /* synthetic */ void zzg(zzhz zzhzVar, long j) {
        zzhzVar.zze |= 4;
        zzhzVar.zzh = j;
    }

    static /* synthetic */ void zzh(zzhz zzhzVar, long j) {
        zzhzVar.zze |= 8;
        zzhzVar.zzi = j;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0006\u0000\u0001\u0001\u0006\u0006\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဈ\u0001\u0003ဂ\u0002\u0004ဂ\u0003\u0005ဉ\u0004\u0006ဇ\u0005", new Object[]{"zze", "zzf", zzhy.zzc(), "zzg", "zzh", "zzi", "zzj", "zzk"});
        }
        if (i2 == 3) {
            return new zzhz();
        }
        zzhu zzhuVar = null;
        if (i2 == 4) {
            return new zzhv(zzhuVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }

    public final boolean zzi() {
        return this.zzk;
    }
}
