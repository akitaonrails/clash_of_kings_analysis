package com.google.android.gms.internal.contextmanager;

import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzou extends zzow {
    zzou(Unsafe unsafe) {
        super(unsafe);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final double zza(Object obj, long j) {
        return Double.longBitsToDouble(zzk(obj, j));
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final float zzb(Object obj, long j) {
        return Float.intBitsToFloat(zzj(obj, j));
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final void zzc(Object obj, long j, boolean z) {
        if (zzox.zzb) {
            zzox.zzD(obj, j, z ? (byte) 1 : (byte) 0);
        } else {
            zzox.zzE(obj, j, z ? (byte) 1 : (byte) 0);
        }
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final void zzd(Object obj, long j, byte b) {
        if (zzox.zzb) {
            zzox.zzD(obj, j, b);
        } else {
            zzox.zzE(obj, j, b);
        }
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final void zze(Object obj, long j, double d) {
        zzo(obj, j, Double.doubleToLongBits(d));
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final void zzf(Object obj, long j, float f) {
        zzn(obj, j, Float.floatToIntBits(f));
    }

    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final boolean zzg(Object obj, long j) {
        return zzox.zzb ? zzox.zzt(obj, j) : zzox.zzu(obj, j);
    }
}
