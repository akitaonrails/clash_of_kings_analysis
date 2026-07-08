package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzajc extends zzbff implements zzbgt {
    private static final zzajc zza;
    private int zzb;
    private zzbfp zzf = zzbff.zzaj();
    private String zzg = "";

    static {
        zzajc zzajcVar = new zzajc();
        zza = zzajcVar;
        zzbff.zzan(zzajc.class, zzajcVar);
    }

    private zzajc() {
    }

    @Override // com.google.android.gms.internal.gtm.zzbff
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzam(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0001\u0000\u0001\u001a\u0002ဈ\u0000", new Object[]{"zzb", "zzf", "zzg"});
        }
        if (i2 == 3) {
            return new zzajc();
        }
        zzaja zzajaVar = null;
        if (i2 == 4) {
            return new zzajb(zzajaVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
