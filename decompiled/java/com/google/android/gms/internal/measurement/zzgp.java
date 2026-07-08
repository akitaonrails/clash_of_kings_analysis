package com.google.android.gms.internal.measurement;

import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgp extends zzkf implements zzln {
    private static final zzgp zza;
    private zzkm zzd = zzbE();

    static {
        zzgp zzgpVar = new zzgp();
        zza = zzgpVar;
        zzkf.zzbL(zzgp.class, zzgpVar);
    }

    private zzgp() {
    }

    public static zzgp zzc() {
        return zza;
    }

    public final int zza() {
        return this.zzd.size();
    }

    public final List zzd() {
        return this.zzd;
    }

    @Override // com.google.android.gms.internal.measurement.zzkf
    protected final Object zzl(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzbI(zza, "\u0001\u0001\u0000\u0000\u0001\u0001\u0001\u0000\u0001\u0000\u0001\u001b", new Object[]{"zzd", zzgr.class});
        }
        if (i2 == 3) {
            return new zzgp();
        }
        zzgn zzgnVar = null;
        if (i2 == 4) {
            return new zzgo(zzgnVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
