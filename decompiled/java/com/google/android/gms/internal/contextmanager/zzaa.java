package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.awareness.snapshot.TimeIntervalsResult;
import com.google.android.gms.awareness.state.TimeIntervals;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzaa implements TimeIntervalsResult {
    final /* synthetic */ zzaq zza;

    zzaa(zzac zzacVar, zzaq zzaqVar) {
        this.zza = zzaqVar;
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zza.getStatus();
    }

    @Override // com.google.android.gms.awareness.snapshot.TimeIntervalsResult
    public final TimeIntervals getTimeIntervals() {
        zzz zzzVarZza = this.zza.zza();
        if (zzzVarZza == null) {
            return null;
        }
        return zzzVarZza.zzd();
    }
}
