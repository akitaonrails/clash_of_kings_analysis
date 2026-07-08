package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmc extends zzqm implements zzrv {
    private static final zzmc zzb;
    private int zzd;
    private String zze = "";
    private long zzf;

    static {
        zzmc zzmcVar = new zzmc();
        zzb = zzmcVar;
        zzqm.zzH(zzmc.class, zzmcVar);
    }

    private zzmc() {
    }

    public static zzmb zza() {
        return (zzmb) zzb.zzv();
    }

    static /* synthetic */ void zzd(zzmc zzmcVar, String str) {
        str.getClass();
        zzmcVar.zzd |= 1;
        zzmcVar.zze = str;
    }

    static /* synthetic */ void zze(zzmc zzmcVar, long j) {
        zzmcVar.zzd |= 2;
        zzmcVar.zzf = j;
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဂ\u0001", new Object[]{"zzd", "zze", "zzf"});
        }
        if (i2 == 3) {
            return new zzmc();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzmb(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
