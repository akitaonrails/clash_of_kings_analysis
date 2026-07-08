package com.google.android.gms.internal.wearable;

import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzem extends zzen {
    zzem(Unsafe unsafe) {
        super(unsafe);
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final double zza(Object obj, long j) {
        return Double.longBitsToDouble(zzk(obj, j));
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final float zzb(Object obj, long j) {
        return Float.intBitsToFloat(zzj(obj, j));
    }

    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.wearable.zzeo.zzi(java.lang.Object, long, boolean):void */
    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.wearable.zzeo.zzj(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 boolean)' in method call: com.google.android.gms.internal.wearable.zzeo.zzi(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 boolean)' in method call: com.google.android.gms.internal.wearable.zzeo.zzj(java.lang.Object, long, boolean):void */
    @Override // com.google.android.gms.internal.wearable.zzen
    public final void zzc(Object obj, long j, boolean z) {
        if (zzeo.zzb) {
            zzeo.zzi(obj, j, z);
        } else {
            zzeo.zzj(obj, j, z);
        }
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final void zzd(Object obj, long j, byte b) {
        if (zzeo.zzb) {
            zzeo.zzD(obj, j, b);
        } else {
            zzeo.zzE(obj, j, b);
        }
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final void zze(Object obj, long j, double d) {
        zzo(obj, j, Double.doubleToLongBits(d));
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final void zzf(Object obj, long j, float f) {
        zzn(obj, j, Float.floatToIntBits(f));
    }

    @Override // com.google.android.gms.internal.wearable.zzen
    public final boolean zzg(Object obj, long j) {
        return zzeo.zzb ? zzeo.zzt(obj, j) : zzeo.zzu(obj, j);
    }
}
