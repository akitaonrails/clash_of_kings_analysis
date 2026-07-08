package com.google.android.gms.games.internal;

import com.google.android.gms.games.GamesStatusUtils;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzbj extends zza {
    final TaskCompletionSource zza;

    zzbj(TaskCompletionSource taskCompletionSource) {
        this.zza = taskCompletionSource;
    }

    @Override // com.google.android.gms.games.internal.zza, com.google.android.gms.games.internal.zzcb
    public final void zzu(int i, boolean z) {
        if (i == 0) {
            this.zza.setResult(Boolean.valueOf(z));
        } else {
            GamesStatusUtils.zza(this.zza, i);
        }
    }
}
