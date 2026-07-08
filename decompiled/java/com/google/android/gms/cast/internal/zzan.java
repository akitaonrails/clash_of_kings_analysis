package com.google.android.gms.cast.internal;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzan implements zzau {
    final /* synthetic */ zzas zza;

    zzan(zzas zzasVar) {
        this.zza = zzasVar;
    }

    @Override // com.google.android.gms.cast.internal.zzau
    public final void zza(long j, int i, Object obj) {
        if (i != 0) {
            this.zza.zzB.setException(new IOException("storing session is timeout"));
        }
    }

    @Override // com.google.android.gms.cast.internal.zzau
    public final void zzb(long j) {
        this.zza.zzB.setResult(null);
    }
}
