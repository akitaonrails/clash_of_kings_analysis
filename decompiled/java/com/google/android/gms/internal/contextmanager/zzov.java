package com.google.android.gms.internal.contextmanager;

import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzov extends zzow {
    zzov(Unsafe unsafe) {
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

    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.contextmanager.zzox.zzk(java.lang.Object, long, boolean):void */
    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.contextmanager.zzox.zzl(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 'z' boolean)' in method call: com.google.android.gms.internal.contextmanager.zzox.zzk(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 'z' boolean)' in method call: com.google.android.gms.internal.contextmanager.zzox.zzl(java.lang.Object, long, boolean):void */
    @Override // com.google.android.gms.internal.contextmanager.zzow
    public final void zzc(Object obj, long j, boolean z) {
        if (zzox.zzb) {
            zzox.zzk(obj, j, z);
        } else {
            zzox.zzl(obj, j, z);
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
