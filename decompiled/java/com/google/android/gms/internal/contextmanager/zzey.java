package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzey extends zzmf<zzey, zzex> implements zzno {
    private static final zzey zza;
    private int zze;
    private String zzf = "";
    private String zzg = "";
    private String zzh = "";

    static {
        zzey zzeyVar = new zzey();
        zza = zzeyVar;
        zzmf.zzH(zzey.class, zzeyVar);
    }

    private zzey() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0000\u0000\u0001ဈ\u0000\u0002ဈ\u0001\u0003ဈ\u0002", new Object[]{"zze", "zzf", "zzg", "zzh"});
        }
        if (i2 == 3) {
            return new zzey();
        }
        zzew zzewVar = null;
        if (i2 == 4) {
            return new zzex(zzewVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
