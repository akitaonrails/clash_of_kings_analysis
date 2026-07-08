package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdx extends zzmb<zzdx, zzdw> implements zzno {
    private static final zzdx zze;
    private byte zzf = 2;

    static {
        zzdx zzdxVar = new zzdx();
        zze = zzdxVar;
        zzmf.zzH(zzdx.class, zzdxVar);
    }

    private zzdx() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzf);
        }
        zzdv zzdvVar = null;
        if (i2 == 2) {
            return zzG(zze, "\u0001\u0000", null);
        }
        if (i2 == 3) {
            return new zzdx();
        }
        if (i2 == 4) {
            return new zzdw(zzdvVar);
        }
        if (i2 == 5) {
            return zze;
        }
        this.zzf = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
