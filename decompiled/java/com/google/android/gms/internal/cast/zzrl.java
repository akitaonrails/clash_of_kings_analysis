package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrl implements zzrs {
    private final zzrs[] zza;

    zzrl(zzrs... zzrsVarArr) {
        this.zza = zzrsVarArr;
    }

    @Override // com.google.android.gms.internal.cast.zzrs
    public final zzrr zzb(Class cls) {
        zzrs[] zzrsVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            zzrs zzrsVar = zzrsVarArr[i];
            if (zzrsVar.zzc(cls)) {
                return zzrsVar.zzb(cls);
            }
        }
        throw new UnsupportedOperationException("No factory is available for message type: ".concat(String.valueOf(cls.getName())));
    }

    @Override // com.google.android.gms.internal.cast.zzrs
    public final boolean zzc(Class cls) {
        zzrs[] zzrsVarArr = this.zza;
        for (int i = 0; i < 2; i++) {
            if (zzrsVarArr[i].zzc(cls)) {
                return true;
            }
        }
        return false;
    }
}
