package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzct implements zzda {
    private final zzda[] zza;

    zzct(zzda... zzdaVarArr) {
        this.zza = zzdaVarArr;
    }

    @Override // com.google.android.gms.internal.wearable.zzda
    public final zzcz zzb(Class cls) {
        zzda[] zzdaVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            zzda zzdaVar = zzdaVarArr[i];
            if (zzdaVar.zzc(cls)) {
                return zzdaVar.zzb(cls);
            }
        }
        throw new UnsupportedOperationException("No factory is available for message type: ".concat(String.valueOf(cls.getName())));
    }

    @Override // com.google.android.gms.internal.wearable.zzda
    public final boolean zzc(Class cls) {
        zzda[] zzdaVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            if (zzdaVarArr[i].zzc(cls)) {
                return true;
            }
        }
        return false;
    }
}
