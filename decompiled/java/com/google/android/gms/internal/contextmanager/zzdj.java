package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdj extends zzmf<zzdj, zzdi> implements zzno {
    private static final zzdj zza;
    private int zze;
    private String zzf = "";
    private String zzg = "";
    private zzld zzh = zzld.zzb;

    static {
        zzdj zzdjVar = new zzdj();
        zza = zzdjVar;
        zzmf.zzH(zzdj.class, zzdjVar);
    }

    private zzdj() {
    }

    public static zzdi zza() {
        return zza.zzx();
    }

    public static zzdj zzc(byte[] bArr, zzlp zzlpVar) throws zzmp {
        return (zzdj) zzmf.zzA(zza, bArr, zzlpVar);
    }

    static /* synthetic */ void zzh(zzdj zzdjVar, String str) {
        str.getClass();
        zzdjVar.zze |= 1;
        zzdjVar.zzf = str;
    }

    static /* synthetic */ void zzi(zzdj zzdjVar, String str) {
        str.getClass();
        zzdjVar.zze |= 2;
        zzdjVar.zzg = str;
    }

    static /* synthetic */ void zzj(zzdj zzdjVar, zzld zzldVar) {
        zzdjVar.zze |= 4;
        zzdjVar.zzh = zzldVar;
    }

    public final zzld zzd() {
        return this.zzh;
    }

    public final String zze() {
        return this.zzf;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဈ\u0001\u0003ည\u0002", new Object[]{"zze", "zzf", "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzdj();
        }
        zzdh zzdhVar = null;
        if (i2 == 4) {
            return new zzdi(zzdhVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }

    public final String zzg() {
        return this.zzg;
    }
}
