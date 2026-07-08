package com.google.android.gms.wearable.internal;

import com.google.android.gms.common.api.internal.TaskUtil;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzgj extends zza {
    final /* synthetic */ TaskCompletionSource zza;

    zzgj(zzgl zzglVar, TaskCompletionSource taskCompletionSource) {
        this.zza = taskCompletionSource;
    }

    @Override // com.google.android.gms.wearable.internal.zza, com.google.android.gms.wearable.internal.zzex
    public final void zzy(zzer zzerVar) {
        TaskUtil.setResultOrApiException(zzhf.zza(zzerVar.zza), zzerVar.zzb, this.zza);
    }
}
