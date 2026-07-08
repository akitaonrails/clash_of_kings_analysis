package com.google.android.gms.cast.internal;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzao implements zzau {
    final /* synthetic */ zzau zza;
    final /* synthetic */ zzas zzb;

    zzao(zzas zzasVar, zzau zzauVar) {
        this.zzb = zzasVar;
        this.zza = zzauVar;
    }

    @Override // com.google.android.gms.cast.internal.zzau
    public final void zza(long j, int i, Object obj) {
        if (this.zza != null) {
            if (i == 2001) {
                zzas zzasVar = this.zzb;
                zzasVar.zza.w("Possibility of local queue out of sync with receiver queue. Refetching sequence number. Current Local Sequence Number = %d", Integer.valueOf(zzasVar.zzA));
                this.zzb.zzz.zzl();
                i = 2001;
            }
            this.zza.zza(j, i, obj);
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
