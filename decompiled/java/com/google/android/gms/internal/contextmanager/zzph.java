package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzph extends zzmb<zzph, zzpg> implements zzno {
    private static final zzph zze;
    private byte zzf = 2;

    static {
        zzph zzphVar = new zzph();
        zze = zzphVar;
        zzmf.zzH(zzph.class, zzphVar);
    }

    private zzph() {
    }

    public static zzph zzg() {
        return zze;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzf);
        }
        zzpf zzpfVar = null;
        if (i2 == 2) {
            return zzG(zze, "\u0003\u0000", null);
        }
        if (i2 == 3) {
            return new zzph();
        }
        if (i2 == 4) {
            return new zzpg(zzpfVar);
        }
        if (i2 == 5) {
            return zze;
        }
        this.zzf = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
