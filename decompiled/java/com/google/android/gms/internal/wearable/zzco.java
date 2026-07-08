package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzco extends zzcq {
    private zzco() {
        super(null);
    }

    /* synthetic */ zzco(zzcn zzcnVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.wearable.zzcq
    final void zza(Object obj, long j) {
        ((zzcc) zzeo.zzf(obj, j)).zzb();
    }

    @Override // com.google.android.gms.internal.wearable.zzcq
    final void zzb(Object obj, Object obj2, long j) {
        zzcc zzccVarZzd = (zzcc) zzeo.zzf(obj, j);
        zzcc zzccVar = (zzcc) zzeo.zzf(obj2, j);
        int size = zzccVarZzd.size();
        int size2 = zzccVar.size();
        if (size > 0 && size2 > 0) {
            if (!zzccVarZzd.zzc()) {
                zzccVarZzd = zzccVarZzd.zzd(size2 + size);
            }
            zzccVarZzd.addAll(zzccVar);
        }
        if (size > 0) {
            zzccVar = zzccVarZzd;
        }
        zzeo.zzs(obj, j, zzccVar);
    }
}
