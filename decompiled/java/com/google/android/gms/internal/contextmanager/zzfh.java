package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfh extends zzmf<zzfh, zzfa> implements zzno {
    private static final zzfh zza;
    private int zze;
    private int zzf;
    private int zzg;
    private long zzh;
    private int zzi;
    private int zzj;
    private double zzk;
    private double zzl;
    private long zzm;

    static {
        zzfh zzfhVar = new zzfh();
        zza = zzfhVar;
        zzmf.zzH(zzfh.class, zzfhVar);
    }

    private zzfh() {
    }

    public static zzfa zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzfh zzfhVar, zzfg zzfgVar) {
        zzfhVar.zzf = zzfgVar.zza();
        zzfhVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzfh zzfhVar, double d) {
        zzfhVar.zze |= 32;
        zzfhVar.zzk = d;
    }

    static /* synthetic */ void zze(zzfh zzfhVar, double d) {
        zzfhVar.zze |= 64;
        zzfhVar.zzl = d;
    }

    static /* synthetic */ void zzg(zzfh zzfhVar, long j) {
        zzfhVar.zze |= 128;
        zzfhVar.zzm = j;
    }

    static /* synthetic */ void zzh(zzfh zzfhVar, zzfd zzfdVar) {
        zzfhVar.zzg = zzfdVar.zza();
        zzfhVar.zze |= 2;
    }

    static /* synthetic */ void zzi(zzfh zzfhVar, long j) {
        zzfhVar.zze |= 4;
        zzfhVar.zzh = j;
    }

    static /* synthetic */ void zzj(zzfh zzfhVar, int i) {
        zzfhVar.zze |= 8;
        zzfhVar.zzi = i;
    }

    static /* synthetic */ void zzk(zzfh zzfhVar, int i) {
        zzfhVar.zze |= 16;
        zzfhVar.zzj = i;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\b\u0000\u0001\u0001\b\b\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဌ\u0001\u0003ဂ\u0002\u0004င\u0003\u0005င\u0004\u0006က\u0005\u0007က\u0006\bဂ\u0007", new Object[]{"zze", "zzf", zzfg.zzc(), "zzg", zzfd.zzc(), "zzh", "zzi", "zzj", "zzk", "zzl", "zzm"});
        }
        if (i2 == 3) {
            return new zzfh();
        }
        zzez zzezVar = null;
        if (i2 == 4) {
            return new zzfa(zzezVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
