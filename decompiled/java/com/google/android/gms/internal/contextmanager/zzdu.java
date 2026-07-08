package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdu extends zzmf<zzdu, zzdq> implements zzno {
    public static final zzmd<zzph, zzdu> zza;
    private static final zzdu zze;
    private int zzf;
    private zzem zzh;
    private int zzi;
    private int zzj;
    private int zzk;
    private zzht zzl;
    private zzdx zzm;
    private zzey zzo;
    private byte zzp = 2;
    private String zzg = "";
    private zzmm<String> zzn = zzmf.zzD();

    static {
        zzdu zzduVar = new zzdu();
        zze = zzduVar;
        zzmf.zzH(zzdu.class, zzduVar);
        zza = zzmf.zzy(zzph.zzg(), zzduVar, zzduVar, null, 106879161, zzpd.MESSAGE, zzdu.class);
    }

    private zzdu() {
    }

    public static zzdu zzb(byte[] bArr, zzlp zzlpVar) throws zzmp {
        return (zzdu) zzmf.zzA(zze, bArr, zzlpVar);
    }

    public final zzem zzc() {
        zzem zzemVar = this.zzh;
        return zzemVar == null ? zzem.zzc() : zzemVar;
    }

    public final String zzd() {
        return this.zzg;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzp);
        }
        if (i2 == 2) {
            return zzG(zze, "\u0001\t\u0000\u0001\u0001\n\t\u0000\u0001\u0001\u0001ဈ\u0000\u0002ဉ\u0001\u0004ဌ\u0002\u0005ဌ\u0003\u0006ဌ\u0004\u0007ဉ\u0005\bᐉ\u0006\t\u001a\nဉ\u0007", new Object[]{"zzf", "zzg", "zzh", "zzi", zzea.zzc(), "zzj", zzej.zzc(), "zzk", zzdt.zzc(), "zzl", "zzm", "zzn", "zzo"});
        }
        if (i2 == 3) {
            return new zzdu();
        }
        zzdp zzdpVar = null;
        if (i2 == 4) {
            return new zzdq(zzdpVar);
        }
        if (i2 == 5) {
            return zze;
        }
        this.zzp = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
