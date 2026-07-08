package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzls extends zzqm implements zzrv {
    private static final zzls zzb;
    private int zzd;
    private zzmm zze;
    private boolean zzf;
    private long zzg;
    private int zzh;
    private int zzi;
    private int zzj;
    private int zzk;
    private int zzl;
    private zzof zzm;
    private int zzn;
    private int zzo;
    private boolean zzp;
    private int zzq;
    private int zzr;

    static {
        zzls zzlsVar = new zzls();
        zzb = zzlsVar;
        zzqm.zzH(zzls.class, zzlsVar);
    }

    private zzls() {
    }

    public static zzlr zza() {
        return (zzlr) zzb.zzv();
    }

    public static zzlr zzc(zzls zzlsVar) {
        zzqj zzqjVarZzv = zzb.zzv();
        zzqjVarZzv.zzo(zzlsVar);
        return (zzlr) zzqjVarZzv;
    }

    public static zzls zze() {
        return zzb;
    }

    static /* synthetic */ void zzf(zzls zzlsVar, zzmm zzmmVar) {
        zzmmVar.getClass();
        zzlsVar.zze = zzmmVar;
        zzlsVar.zzd |= 1;
    }

    static /* synthetic */ void zzg(zzls zzlsVar, boolean z) {
        zzlsVar.zzd |= 2;
        zzlsVar.zzf = z;
    }

    static /* synthetic */ void zzh(zzls zzlsVar, long j) {
        zzlsVar.zzd |= 4;
        zzlsVar.zzg = j;
    }

    static /* synthetic */ void zzi(zzls zzlsVar, int i) {
        zzlsVar.zzd |= 64;
        zzlsVar.zzk = i;
    }

    static /* synthetic */ void zzj(zzls zzlsVar, int i) {
        zzlsVar.zzd |= 128;
        zzlsVar.zzl = i;
    }

    static /* synthetic */ void zzk(zzls zzlsVar, int i) {
        zzlsVar.zzd |= 1024;
        zzlsVar.zzo = i;
    }

    static /* synthetic */ void zzl(zzls zzlsVar, boolean z) {
        zzlsVar.zzd |= 2048;
        zzlsVar.zzp = z;
    }

    static /* synthetic */ void zzm(zzls zzlsVar, int i) {
        zzlsVar.zzd |= 4096;
        zzlsVar.zzq = i;
    }

    static /* synthetic */ void zzn(zzls zzlsVar, int i) {
        zzlsVar.zzd |= 8192;
        zzlsVar.zzr = i;
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u000e\u0000\u0001\u0001\u000e\u000e\u0000\u0000\u0000\u0001ဉ\u0000\u0002ဇ\u0001\u0003စ\u0002\u0004ဆ\u0003\u0005ဌ\u0004\u0006ဌ\u0005\u0007င\u0006\bင\u0007\tဉ\b\nဌ\t\u000bင\n\fဇ\u000b\rင\f\u000eင\r", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", "zzi", zzge.zza(), "zzj", zzgb.zza(), "zzk", "zzl", "zzm", "zzn", zzhr.zza(), "zzo", "zzp", "zzq", "zzr"});
        }
        if (i2 == 3) {
            return new zzls();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlr(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
