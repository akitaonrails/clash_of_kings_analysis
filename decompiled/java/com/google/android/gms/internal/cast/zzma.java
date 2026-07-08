package com.google.android.gms.internal.cast;

import com.google.android.gms.drive.DriveFile;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzma extends zzqm implements zzrv {
    private static final zzma zzb;
    private int zzC;
    private int zzD;
    private zzmm zzE;
    private int zzF;
    private zzly zzG;
    private zzmm zzI;
    private int zzJ;
    private int zzK;
    private int zzL;
    private int zzM;
    private int zzN;
    private int zzO;
    private zzov zzP;
    private zzls zzQ;
    private zzlh zzR;
    private zznj zzS;
    private zzoh zzT;
    private zznn zzU;
    private int zzW;
    private zznv zzX;
    private boolean zzZ;
    private boolean zzaa;
    private int zzab;
    private zzlk zzac;
    private zzod zzad;
    private zznd zzae;
    private zzme zzaf;
    private zznt zzag;
    private zzon zzah;
    private zzmg zzai;
    private int zzaj;
    private int zzak;
    private int zzal;
    private zzpa zzan;
    private int zzd;
    private int zze;
    private long zzf;
    private long zzg;
    private int zzh;
    private zzmz zzi;
    private zzob zzj;
    private zzmx zzk;
    private zzms zzl;
    private zzlw zzm;
    private zznz zzn;
    private zzlo zzo;
    private zzot zzp;
    private zzmq zzr;
    private zzfv zzs;
    private zznr zzv;
    private byte zzao = 2;
    private String zzq = "";
    private String zzt = "";
    private String zzu = "";
    private String zzw = "";
    private zzqr zzx = zzy();
    private zzqu zzy = zzA();
    private zzqu zzz = zzA();
    private zzqu zzA = zzA();
    private zzqu zzB = zzA();
    private zzqu zzH = zzA();
    private zzqu zzV = zzA();
    private zzqu zzY = zzA();
    private zzqu zzam = zzA();

    static {
        zzma zzmaVar = new zzma();
        zzb = zzmaVar;
        zzqm.zzH(zzma.class, zzmaVar);
    }

    private zzma() {
    }

    public static zzlz zzc() {
        return (zzlz) zzb.zzv();
    }

    public static zzlz zzd(zzma zzmaVar) {
        zzqj zzqjVarZzv = zzb.zzv();
        zzqjVarZzv.zzo(zzmaVar);
        return (zzlz) zzqjVarZzv;
    }

    static /* synthetic */ void zzf(zzma zzmaVar, int i) {
        zzmaVar.zzd |= DriveFile.MODE_WRITE_ONLY;
        zzmaVar.zzO = i;
    }

    static /* synthetic */ void zzg(zzma zzmaVar, zzls zzlsVar) {
        zzlsVar.getClass();
        zzmaVar.zzQ = zzlsVar;
        zzmaVar.zzd |= Integer.MIN_VALUE;
    }

    static /* synthetic */ void zzh(zzma zzmaVar, zzlq zzlqVar) {
        zzlqVar.getClass();
        zzqu zzquVar = zzmaVar.zzV;
        if (!zzquVar.zzc()) {
            zzmaVar.zzV = zzqm.zzB(zzquVar);
        }
        zzmaVar.zzV.add(zzlqVar);
    }

    static /* synthetic */ void zzi(zzma zzmaVar, zzlk zzlkVar) {
        zzlkVar.getClass();
        zzmaVar.zzac = zzlkVar;
        zzmaVar.zze |= 512;
    }

    static /* synthetic */ void zzj(zzma zzmaVar, zzme zzmeVar) {
        zzmeVar.getClass();
        zzmaVar.zzaf = zzmeVar;
        zzmaVar.zze |= 4096;
    }

    static /* synthetic */ void zzk(zzma zzmaVar, long j) {
        zzmaVar.zzd |= 2;
        zzmaVar.zzg = j;
    }

    static /* synthetic */ void zzl(zzma zzmaVar, String str) {
        zzmaVar.zzd |= 2048;
        zzmaVar.zzq = str;
    }

    static /* synthetic */ void zzm(zzma zzmaVar, String str) {
        str.getClass();
        zzmaVar.zzd |= 16384;
        zzmaVar.zzt = str;
    }

    static /* synthetic */ void zzn(zzma zzmaVar, String str) {
        str.getClass();
        zzmaVar.zzd |= 32768;
        zzmaVar.zzu = str;
    }

    static /* synthetic */ void zzo(zzma zzmaVar, String str) {
        zzmaVar.zzd |= 131072;
        zzmaVar.zzw = str;
    }

    public final zzls zza() {
        zzls zzlsVar = this.zzQ;
        return zzlsVar == null ? zzls.zze() : zzlsVar;
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzao);
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001=\u0000\u0002\u0001==\u0000\t\u0001\u0001ဂ\u0000\u0002ဂ\u0001\u0003ဌ\u0002\u0004ဉ\u0003\u0005ဉ\u0004\u0006ဉ\u0005\u0007ဉ\u0006\bဉ\u0007\tဈ\u000e\nဉ\b\u000bဉ\t\fဉ\n\rဈ\u000b\u000eဉ\f\u000fဉ\r\u0010ဉ\u0010\u0011ဈ\u0011\u0012\u0016\u0013\u001b\u0014\u001b\u0015\u001b\u0016\u001b\u0017ဌ\u0012\u0018ဉ\u0016\u0019\u001b\u001aဉ\u0017\u001bဌ\u0019\u001cင\u001a\u001dင\u001b\u001eင\u001c\u001fဆ\u001d ဉ\u001e!ဉ\u001f\"ဉ #ဌ\u0013$ဉ\u0014%ᐉ!&ဉ\"'ဉ#(\u001b)ဌ$*ဉ%+\u001b,ဌ\u0018-ဇ&.ဇ'/ဌ(0ဉ)1င\u00152ဉ*3ဉ+4ဉ-5ဉ.6ဉ/7ဌ08ဌ19ဌ2:\u001b;ဈ\u000f<ဉ3=ဉ,", new Object[]{"zzd", "zze", "zzf", "zzg", "zzh", zzkf.zza(), "zzi", "zzj", "zzk", "zzl", "zzm", "zzt", "zzn", "zzo", "zzp", "zzq", "zzr", "zzs", "zzv", "zzw", "zzx", "zzy", zznb.class, "zzz", zznf.class, "zzA", zzmi.class, "zzB", zzoj.class, "zzC", zzjz.zza(), "zzG", "zzH", zzmm.class, "zzI", "zzK", zzig.zza(), "zzL", "zzM", "zzN", "zzO", "zzP", "zzQ", "zzR", "zzD", zzjt.zza(), "zzE", "zzS", "zzT", "zzU", "zzV", zzlq.class, "zzW", zzjw.zza(), "zzX", "zzY", zzlu.class, "zzJ", zzid.zza(), "zzZ", "zzaa", "zzab", zzhx.zza(), "zzac", "zzF", "zzad", "zzae", "zzag", "zzah", "zzai", "zzaj", zzgt.zza(), "zzak", zziy.zza(), "zzal", zzgq.zza(), "zzam", zzop.class, "zzu", "zzan", "zzaf"});
        }
        if (i2 == 3) {
            return new zzma();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlz(zzleVar);
        }
        if (i2 == 5) {
            return zzb;
        }
        this.zzao = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
