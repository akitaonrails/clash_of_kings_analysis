package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhfp extends zzgzu implements zzhbf {
    private static final zzhfp zzb;
    private int zzd;
    private int zze;
    private zzher zzg;
    private zzhev zzh;
    private int zzi;
    private int zzl;
    private byte zzn = 2;
    private String zzf = "";
    private zzgzz zzj = zzaJ();
    private String zzk = "";
    private zzhad zzm = zzgzu.zzaN();

    static {
        zzhfp zzhfpVar = new zzhfp();
        zzb = zzhfpVar;
        zzgzu.zzaU(zzhfp.class, zzhfpVar);
    }

    private zzhfp() {
    }

    public static zzhfo zzc() {
        return (zzhfo) zzb.zzaA();
    }

    static /* synthetic */ void zzf(zzhfp zzhfpVar, int i) {
        zzhfpVar.zzd |= 1;
        zzhfpVar.zze = i;
    }

    static /* synthetic */ void zzg(zzhfp zzhfpVar, String str) {
        str.getClass();
        zzhfpVar.zzd |= 2;
        zzhfpVar.zzf = str;
    }

    static /* synthetic */ void zzh(zzhfp zzhfpVar, zzher zzherVar) {
        zzherVar.getClass();
        zzhfpVar.zzg = zzherVar;
        zzhfpVar.zzd |= 4;
    }

    static /* synthetic */ void zzi(zzhfp zzhfpVar, String str) {
        str.getClass();
        zzhad zzhadVar = zzhfpVar.zzm;
        if (!zzhadVar.zzc()) {
            zzhfpVar.zzm = zzgzu.zzaO(zzhadVar);
        }
        zzhfpVar.zzm.add(str);
    }

    static /* synthetic */ void zzj(zzhfp zzhfpVar, int i) {
        zzhfpVar.zzl = i - 1;
        zzhfpVar.zzd |= 64;
    }

    public final int zza() {
        return this.zzm.size();
    }

    public final String zze() {
        return this.zzf;
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzn);
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0001\t\u0000\u0001\u0001\t\t\u0000\u0002\u0003\u0001ᔄ\u0000\u0002ဈ\u0001\u0003ᐉ\u0002\u0004ᐉ\u0003\u0005င\u0004\u0006\u0016\u0007ဈ\u0005\b᠌\u0006\t\u001a", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", "zzi", "zzj", "zzk", "zzl", zzhfm.zza, "zzm"});
        }
        if (i2 == 3) {
            return new zzhfp();
        }
        zzhdp zzhdpVar = null;
        if (i2 == 4) {
            return new zzhfo(zzhdpVar);
        }
        if (i2 == 5) {
            return zzb;
        }
        this.zzn = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
