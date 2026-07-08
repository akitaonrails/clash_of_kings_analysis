package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.awareness.snapshot.BeaconStateResult;
import com.google.android.gms.awareness.state.BeaconState;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzaj implements BeaconStateResult {
    final /* synthetic */ zzaq zza;

    zzaj(zzak zzakVar, zzaq zzaqVar) {
        this.zza = zzaqVar;
    }

    @Override // com.google.android.gms.awareness.snapshot.BeaconStateResult
    public final BeaconState getBeaconState() {
        zzz zzzVarZza = this.zza.zza();
        if (zzzVarZza == null) {
            return null;
        }
        return zzzVarZza.zzb();
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zza.getStatus();
    }
}
