package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.awareness.snapshot.HeadphoneStateResult;
import com.google.android.gms.awareness.state.HeadphoneState;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzaf implements HeadphoneStateResult {
    final /* synthetic */ zzaq zza;

    zzaf(zzag zzagVar, zzaq zzaqVar) {
        this.zza = zzaqVar;
    }

    @Override // com.google.android.gms.awareness.snapshot.HeadphoneStateResult
    public final HeadphoneState getHeadphoneState() {
        zzz zzzVarZza = this.zza.zza();
        if (zzzVarZza == null) {
            return null;
        }
        return zzzVarZza.zzc();
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zza.getStatus();
    }
}
