package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzasj extends zzgzu implements zzhbf {
    private static final zzasj zzb;
    private int zzd;
    private int zze;

    static {
        zzasj zzasjVar = new zzasj();
        zzb = zzasjVar;
        zzgzu.zzaU(zzasj.class, zzasjVar);
    }

    private zzasj() {
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0001\u0001\u0000\u0001\u0001\u0001\u0001\u0000\u0000\u0000\u0001᠌\u0000", new Object[]{"zzd", "zze", zzasn.zza});
        }
        if (i2 == 3) {
            return new zzasj();
        }
        zzasf zzasfVar = null;
        if (i2 == 4) {
            return new zzasi(zzasfVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
