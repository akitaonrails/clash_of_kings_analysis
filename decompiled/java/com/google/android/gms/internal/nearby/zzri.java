package com.google.android.gms.internal.nearby;

import com.google.android.gms.nearby.uwb.UwbAddress;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzri extends zzpd {
    final /* synthetic */ TaskCompletionSource zza;

    zzri(zzrs zzrsVar, TaskCompletionSource taskCompletionSource) {
        this.zza = taskCompletionSource;
    }

    @Override // com.google.android.gms.internal.nearby.zzpe
    public final void zzd(zzqq zzqqVar) {
        this.zza.setResult(new UwbAddress(zzqqVar.zzb()));
    }
}
