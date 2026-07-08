package com.google.android.gms.internal.instantapps;

import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzfe extends zzff {
    zzfe(Unsafe unsafe) {
        super(unsafe);
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final double zza(Object obj, long j) {
        return Double.longBitsToDouble(zzk(obj, j));
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final float zzb(Object obj, long j) {
        return Float.intBitsToFloat(zzj(obj, j));
    }

    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.instantapps.zzfg.zzk(java.lang.Object, long, boolean):void */
    /* JADX WARN: Failed to inline method: com.google.android.gms.internal.instantapps.zzfg.zzl(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 boolean)' in method call: com.google.android.gms.internal.instantapps.zzfg.zzk(java.lang.Object, long, boolean):void */
    /* JADX WARN: Unknown register number '(r5v0 boolean)' in method call: com.google.android.gms.internal.instantapps.zzfg.zzl(java.lang.Object, long, boolean):void */
    @Override // com.google.android.gms.internal.instantapps.zzff
    public final void zzc(Object obj, long j, boolean z) {
        if (zzfg.zzb) {
            zzfg.zzk(obj, j, z);
        } else {
            zzfg.zzl(obj, j, z);
        }
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final void zzd(Object obj, long j, byte b) {
        if (zzfg.zzb) {
            zzfg.zzD(obj, j, b);
        } else {
            zzfg.zzE(obj, j, b);
        }
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final void zze(Object obj, long j, double d) {
        zzo(obj, j, Double.doubleToLongBits(d));
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final void zzf(Object obj, long j, float f) {
        zzn(obj, j, Float.floatToIntBits(f));
    }

    @Override // com.google.android.gms.internal.instantapps.zzff
    public final boolean zzg(Object obj, long j) {
        return zzfg.zzb ? zzfg.zzt(obj, j) : zzfg.zzu(obj, j);
    }
}
