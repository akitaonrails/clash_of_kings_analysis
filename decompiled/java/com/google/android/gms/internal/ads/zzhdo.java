package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhdo extends zzgzu implements zzhbf {
    private static final zzhdo zzb;
    private zzhad zzd = zzaN();

    static {
        zzhdo zzhdoVar = new zzhdo();
        zzb = zzhdoVar;
        zzgzu.zzaU(zzhdo.class, zzhdoVar);
    }

    private zzhdo() {
    }

    public static zzhdn zza() {
        return (zzhdn) zzb.zzaA();
    }

    static /* synthetic */ void zzd(zzhdo zzhdoVar, zzhdm zzhdmVar) {
        zzhdmVar.getClass();
        zzhad zzhadVar = zzhdoVar.zzd;
        if (!zzhadVar.zzc()) {
            zzhdoVar.zzd = zzgzu.zzaO(zzhadVar);
        }
        zzhdoVar.zzd.add(zzhdmVar);
    }

    @Override // com.google.android.gms.internal.ads.zzgzu
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzaR(zzb, "\u0000\u0001\u0000\u0000\u0001\u0001\u0001\u0000\u0001\u0000\u0001\u001b", new Object[]{"zzd", zzhdm.class});
        }
        if (i2 == 3) {
            return new zzhdo();
        }
        zzhdk zzhdkVar = null;
        if (i2 == 4) {
            return new zzhdn(zzhdkVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
