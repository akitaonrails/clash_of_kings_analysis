package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrg extends zzri {
    private zzrg() {
        super(null);
    }

    /* synthetic */ zzrg(zzrf zzrfVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.cast.zzri
    final void zza(Object obj, long j) {
        ((zzqu) zztg.zzf(obj, j)).zzb();
    }

    @Override // com.google.android.gms.internal.cast.zzri
    final void zzb(Object obj, Object obj2, long j) {
        zzqu zzquVarZzg = (zzqu) zztg.zzf(obj, j);
        zzqu zzquVar = (zzqu) zztg.zzf(obj2, j);
        int size = zzquVarZzg.size();
        int size2 = zzquVar.size();
        if (size > 0 && size2 > 0) {
            if (!zzquVarZzg.zzc()) {
                zzquVarZzg = zzquVarZzg.zzg(size2 + size);
            }
            zzquVarZzg.addAll(zzquVar);
        }
        if (size > 0) {
            zzquVar = zzquVarZzg;
        }
        zztg.zzs(obj, j, zzquVar);
    }
}
