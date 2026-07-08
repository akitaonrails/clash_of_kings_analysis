package com.google.android.gms.internal.fitness;

import com.google.android.gms.common.api.internal.BaseImplementation;
import com.google.android.gms.fitness.result.SessionReadResult;

/* JADX INFO: compiled from: com.google.android.gms:play-services-fitness@@21.1.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzem extends zzci {
    private final BaseImplementation.ResultHolder zza;

    @Override // com.google.android.gms.internal.fitness.zzcj
    public final void zzd(SessionReadResult sessionReadResult) {
        this.zza.setResult(sessionReadResult);
    }
}
