package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdg extends zzmf<zzdg, zzdc> implements zzno {
    private static final zzdg zza;
    private int zze;
    private int zzf;
    private long zzg;
    private int zzh;
    private int zzi;
    private int zzj;
    private int zzk;
    private int zzl;
    private int zzm;

    static {
        zzdg zzdgVar = new zzdg();
        zza = zzdgVar;
        zzmf.zzH(zzdg.class, zzdgVar);
    }

    private zzdg() {
    }

    public static zzdc zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzdg zzdgVar, zzdf zzdfVar) {
        zzdgVar.zzf = zzdfVar.zza();
        zzdgVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzdg zzdgVar, zzjj zzjjVar) {
        zzdgVar.zzk = zzjjVar.zza();
        zzdgVar.zze |= 32;
    }

    static /* synthetic */ void zze(zzdg zzdgVar, zzjm zzjmVar) {
        zzdgVar.zzl = zzjmVar.zza();
        zzdgVar.zze |= 64;
    }

    static /* synthetic */ void zzg(zzdg zzdgVar, zzjp zzjpVar) {
        zzdgVar.zzm = zzjpVar.zza();
        zzdgVar.zze |= 128;
    }

    static /* synthetic */ void zzh(zzdg zzdgVar, long j) {
        zzdgVar.zze |= 2;
        zzdgVar.zzg = j;
    }

    static /* synthetic */ void zzi(zzdg zzdgVar, zzjg zzjgVar) {
        zzdgVar.zzh = zzjgVar.zza();
        zzdgVar.zze |= 4;
    }

    static /* synthetic */ void zzj(zzdg zzdgVar, zzja zzjaVar) {
        zzdgVar.zzi = zzjaVar.zza();
        zzdgVar.zze |= 8;
    }

    static /* synthetic */ void zzk(zzdg zzdgVar, zzjd zzjdVar) {
        zzdgVar.zzj = zzjdVar.zza();
        zzdgVar.zze |= 16;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\b\u0000\u0001\u0001\b\b\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003ဌ\u0002\u0004ဌ\u0003\u0005ဌ\u0004\u0006ဌ\u0005\u0007ဌ\u0006\bဌ\u0007", new Object[]{"zze", "zzf", zzdf.zzc(), "zzg", "zzh", zzjg.zzc(), "zzi", zzja.zzc(), "zzj", zzjd.zzc(), "zzk", zzjj.zzc(), "zzl", zzjm.zzc(), "zzm", zzjp.zzc()});
        }
        if (i2 == 3) {
            return new zzdg();
        }
        zzdb zzdbVar = null;
        if (i2 == 4) {
            return new zzdc(zzdbVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
