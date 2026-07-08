package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.awareness.snapshot.BeaconStateResult;
import com.google.android.gms.common.api.PendingResult;
import com.google.android.gms.common.api.Result;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzak extends zzi<BeaconStateResult, zzaq> {
    zzak(zzam zzamVar, PendingResult pendingResult) {
        super(pendingResult);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzi
    protected final /* bridge */ /* synthetic */ Result zza(Result result) {
        return new zzaj(this, (zzaq) result);
    }
}
