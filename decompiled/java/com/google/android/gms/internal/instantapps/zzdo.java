package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdo implements zzdv {
    private final zzdv[] zza;

    zzdo(zzdv... zzdvVarArr) {
        this.zza = zzdvVarArr;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdv
    public final zzdu zzb(Class<?> cls) {
        zzdv[] zzdvVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            zzdv zzdvVar = zzdvVarArr[i];
            if (zzdvVar.zzc(cls)) {
                return zzdvVar.zzb(cls);
            }
        }
        String strValueOf = String.valueOf(cls.getName());
        throw new UnsupportedOperationException(strValueOf.length() != 0 ? "No factory is available for message type: ".concat(strValueOf) : new String("No factory is available for message type: "));
    }

    @Override // com.google.android.gms.internal.instantapps.zzdv
    public final boolean zzc(Class<?> cls) {
        zzdv[] zzdvVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            if (zzdvVarArr[i].zzc(cls)) {
                return true;
            }
        }
        return false;
    }
}
