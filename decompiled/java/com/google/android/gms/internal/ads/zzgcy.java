package com.google.android.gms.internal.ads;

import com.google.common.util.concurrent.ListenableFuture;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzgcy extends zzgcz {
    zzgcy(ListenableFuture listenableFuture, Class cls, zzfws zzfwsVar) {
        super(listenableFuture, cls, zzfwsVar);
    }

    @Override // com.google.android.gms.internal.ads.zzgcz
    final /* synthetic */ Object zze(Object obj, Throwable th) throws Exception {
        return ((zzfws) obj).apply(th);
    }

    @Override // com.google.android.gms.internal.ads.zzgcz
    final void zzf(Object obj) {
        zzc(obj);
    }
}
