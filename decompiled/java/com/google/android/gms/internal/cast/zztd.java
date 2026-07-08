package com.google.android.gms.internal.cast;

import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zztd extends zztf {
    zztd(Unsafe unsafe) {
        super(unsafe);
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final double zza(Object obj, long j) {
        return Double.longBitsToDouble(zzk(obj, j));
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final float zzb(Object obj, long j) {
        return Float.intBitsToFloat(zzj(obj, j));
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final void zzc(Object obj, long j, boolean z) {
        if (zztg.zzb) {
            zztg.zzD(obj, j, z ? (byte) 1 : (byte) 0);
        } else {
            zztg.zzE(obj, j, z ? (byte) 1 : (byte) 0);
        }
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final void zzd(Object obj, long j, byte b) {
        if (zztg.zzb) {
            zztg.zzD(obj, j, b);
        } else {
            zztg.zzE(obj, j, b);
        }
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final void zze(Object obj, long j, double d) {
        zzo(obj, j, Double.doubleToLongBits(d));
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final void zzf(Object obj, long j, float f) {
        zzn(obj, j, Float.floatToIntBits(f));
    }

    @Override // com.google.android.gms.internal.cast.zztf
    public final boolean zzg(Object obj, long j) {
        return zztg.zzb ? zztg.zzt(obj, j) : zztg.zzu(obj, j);
    }
}
