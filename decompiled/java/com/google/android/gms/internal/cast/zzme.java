package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzme extends zzqm implements zzrv {
    private static final zzme zzb;
    private int zzd;
    private long zzf;
    private long zzg;
    private int zzi;
    private boolean zzj;
    private long zzl;
    private long zzm;
    private String zze = "";
    private zzqu zzh = zzA();
    private String zzk = "";

    static {
        zzme zzmeVar = new zzme();
        zzb = zzmeVar;
        zzqm.zzH(zzme.class, zzmeVar);
    }

    private zzme() {
    }

    public static zzmd zza() {
        return (zzmd) zzb.zzv();
    }

    static /* synthetic */ void zzd(zzme zzmeVar, String str) {
        str.getClass();
        zzmeVar.zzd |= 1;
        zzmeVar.zze = str;
    }

    static /* synthetic */ void zze(zzme zzmeVar, long j) {
        zzmeVar.zzd |= 2;
        zzmeVar.zzf = j;
    }

    static /* synthetic */ void zzf(zzme zzmeVar, long j) {
        zzmeVar.zzd |= 4;
        zzmeVar.zzg = j;
    }

    static /* synthetic */ void zzg(zzme zzmeVar, Iterable iterable) {
        zzqu zzquVar = zzmeVar.zzh;
        if (!zzquVar.zzc()) {
            zzmeVar.zzh = zzqm.zzB(zzquVar);
        }
        zzpe.zzr(iterable, zzmeVar.zzh);
    }

    static /* synthetic */ void zzh(zzme zzmeVar, int i) {
        zzmeVar.zzd |= 8;
        zzmeVar.zzi = i;
    }

    static /* synthetic */ void zzi(zzme zzmeVar, boolean z) {
        zzmeVar.zzd |= 16;
        zzmeVar.zzj = z;
    }

    static /* synthetic */ void zzj(zzme zzmeVar, String str) {
        str.getClass();
        zzmeVar.zzd |= 32;
        zzmeVar.zzk = str;
    }

    static /* synthetic */ void zzk(zzme zzmeVar, long j) {
        zzmeVar.zzd |= 64;
        zzmeVar.zzl = j;
    }

    static /* synthetic */ void zzl(zzme zzmeVar, long j) {
        zzmeVar.zzd |= 128;
        zzmeVar.zzm = j;
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\t\u0000\u0001\u0001\t\t\u0000\u0001\u0000\u0001ဈ\u0000\u0002ဂ\u0001\u0003ဂ\u0002\u0004\u001b\u0005င\u0003\u0006ဇ\u0004\u0007ဈ\u0005\bဂ\u0006\tဂ\u0007", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", zzmc.class, "zzi", "zzj", "zzk", "zzl", "zzm"});
        }
        if (i2 == 3) {
            return new zzme();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmd(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
