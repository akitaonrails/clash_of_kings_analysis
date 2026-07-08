package com.google.android.gms.internal.nearby;

import com.google.android.gms.nearby.uwb.RangingCapabilities;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrh extends zzou {
    final /* synthetic */ TaskCompletionSource zza;

    zzrh(zzrs zzrsVar, TaskCompletionSource taskCompletionSource) {
        this.zza = taskCompletionSource;
    }

    @Override // com.google.android.gms.internal.nearby.zzov
    public final void zzd(zzps zzpsVar) {
        this.zza.setResult(new RangingCapabilities(zzpsVar.zzc(), zzpsVar.zzb(), zzpsVar.zzd(), zzpsVar.zza(), zztm.zzb(zzpsVar.zze()), zzsq.zzn(1, 2, 3)));
    }
}
