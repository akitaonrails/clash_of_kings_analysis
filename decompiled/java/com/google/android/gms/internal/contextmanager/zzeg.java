package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzeg extends zzmf<zzeg, zzec> implements zzno {
    private static final zzml<Integer, zzej> zza = new zzeb();
    private static final zzeg zze;
    private zzir zzA;
    private zzgp zzC;
    private zzhe zzD;
    private zzix zzE;
    private int zzf;
    private int zzg;
    private zzhz zzi;
    private zzfh zzj;
    private zzgg zzk;
    private zzda zzl;
    private zzhb zzm;
    private zzgm zzn;
    private zzga zzo;
    private zzdg zzp;
    private zzdo zzq;
    private zzfo zzr;
    private zzhh zzs;
    private zzil zzt;
    private zzif zzu;
    private zzev zzv;
    private zzfu zzw;
    private zzgv zzx;
    private zzhn zzy;
    private zzhz zzz;
    private zzmm<zzeg> zzh = zzD();
    private zzmk zzB = zzC();

    static {
        zzeg zzegVar = new zzeg();
        zze = zzegVar;
        zzmf.zzH(zzeg.class, zzegVar);
    }

    private zzeg() {
    }

    private final void zzI() {
        zzmm<zzeg> zzmmVar = this.zzh;
        if (zzmmVar.zzc()) {
            return;
        }
        this.zzh = zzmf.zzE(zzmmVar);
    }

    public static zzec zza() {
        return zze.zzx();
    }

    public static zzeg zzc(byte[] bArr, zzlp zzlpVar) throws zzmp {
        return (zzeg) zzmf.zzA(zze, bArr, zzlpVar);
    }

    static /* synthetic */ void zzd(zzeg zzegVar, zzef zzefVar) {
        zzegVar.zzg = zzefVar.zza();
        zzegVar.zzf |= 1;
    }

    static /* synthetic */ void zze(zzeg zzegVar, zzfh zzfhVar) {
        zzfhVar.getClass();
        zzegVar.zzj = zzfhVar;
        zzegVar.zzf |= 4;
    }

    static /* synthetic */ void zzg(zzeg zzegVar, zzda zzdaVar) {
        zzdaVar.getClass();
        zzegVar.zzl = zzdaVar;
        zzegVar.zzf |= 16;
    }

    static /* synthetic */ void zzh(zzeg zzegVar, zzdg zzdgVar) {
        zzdgVar.getClass();
        zzegVar.zzp = zzdgVar;
        zzegVar.zzf |= 256;
    }

    static /* synthetic */ void zzi(zzeg zzegVar, zzdo zzdoVar) {
        zzdoVar.getClass();
        zzegVar.zzq = zzdoVar;
        zzegVar.zzf |= 512;
    }

    static /* synthetic */ void zzj(zzeg zzegVar, zzeg zzegVar2) {
        zzegVar2.getClass();
        zzegVar.zzI();
        zzegVar.zzh.add(zzegVar2);
    }

    static /* synthetic */ void zzk(zzeg zzegVar, zzif zzifVar) {
        zzifVar.getClass();
        zzegVar.zzu = zzifVar;
        zzegVar.zzf |= 8192;
    }

    static /* synthetic */ void zzl(zzeg zzegVar, zzhn zzhnVar) {
        zzhnVar.getClass();
        zzegVar.zzy = zzhnVar;
        zzegVar.zzf |= 131072;
    }

    static /* synthetic */ void zzm(zzeg zzegVar, Iterable iterable) {
        zzegVar.zzI();
        zzkm.zzr(iterable, zzegVar.zzh);
    }

    static /* synthetic */ void zzn(zzeg zzegVar, zzhz zzhzVar) {
        zzhzVar.getClass();
        zzegVar.zzz = zzhzVar;
        zzegVar.zzf |= 262144;
    }

    static /* synthetic */ void zzo(zzeg zzegVar, zzhz zzhzVar) {
        zzhzVar.getClass();
        zzegVar.zzi = zzhzVar;
        zzegVar.zzf |= 2;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zze, "\u0001\u0019\u0000\u0001\u0001\u0019\u0019\u0000\u0002\u0000\u0001ဌ\u0000\u0002\u001b\u0003ဉ\u0001\u0004ဉ\u0002\u0005ဉ\u0003\u0006ဉ\u0004\u0007ဉ\u0005\bဉ\u0006\tဉ\u0007\nဉ\b\u000bဉ\t\fဉ\n\rဉ\u000b\u000eဉ\f\u000fဉ\r\u0010ဉ\u000e\u0011ဉ\u000f\u0012ဉ\u0010\u0013ဉ\u0011\u0014ဉ\u0012\u0015ဉ\u0013\u0016\u001e\u0017ဉ\u0014\u0018ဉ\u0015\u0019ဉ\u0016", new Object[]{"zzf", "zzg", zzef.zzc(), "zzh", zzeg.class, "zzi", "zzj", "zzk", "zzl", "zzm", "zzn", "zzo", "zzp", "zzq", "zzr", "zzs", "zzt", "zzu", "zzv", "zzw", "zzx", "zzy", "zzz", "zzA", "zzB", zzej.zzc(), "zzC", "zzD", "zzE"});
        }
        if (i2 == 3) {
            return new zzeg();
        }
        zzeb zzebVar = null;
        if (i2 == 4) {
            return new zzec(zzebVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zze;
    }
}
