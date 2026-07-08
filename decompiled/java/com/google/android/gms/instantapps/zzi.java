package com.google.android.gms.instantapps;

import com.google.android.gms.common.api.Status;
import com.google.android.gms.common.api.internal.TaskUtil;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes3.dex */
final class zzi extends com.google.android.gms.internal.instantapps.zzd {
    final /* synthetic */ TaskCompletionSource zza;

    zzi(InstantAppsClient instantAppsClient, TaskCompletionSource taskCompletionSource) {
        this.zza = taskCompletionSource;
    }

    @Override // com.google.android.gms.internal.instantapps.zzd, com.google.android.gms.internal.instantapps.zzr
    public final void zzb(Status status, boolean z) {
        TaskUtil.setResultOrApiException(status, Boolean.valueOf(z), this.zza);
    }
}
