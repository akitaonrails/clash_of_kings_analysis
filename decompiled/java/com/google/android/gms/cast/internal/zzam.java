package com.google.android.gms.cast.internal;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzam implements zzau {
    final /* synthetic */ zzau zza;
    final /* synthetic */ zzas zzb;

    zzam(zzas zzasVar, zzau zzauVar) {
        this.zzb = zzasVar;
        this.zza = zzauVar;
    }

    @Override // com.google.android.gms.cast.internal.zzau
    public final void zza(long j, int i, Object obj) {
        this.zzb.zzy = null;
        zzau zzauVar = this.zza;
        if (zzauVar != null) {
            zzauVar.zza(j, i, obj);
        }
    }

    @Override // com.google.android.gms.cast.internal.zzau
    public final void zzb(long j) {
        zzau zzauVar = this.zza;
        if (zzauVar != null) {
            zzauVar.zzb(j);
        }
    }
}
