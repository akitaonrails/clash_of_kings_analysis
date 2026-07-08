package com.google.android.gms.internal.contextmanager;

import android.location.Location;
import com.google.android.gms.awareness.snapshot.LocationResult;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzah implements LocationResult {
    final /* synthetic */ zzaq zza;

    zzah(zzai zzaiVar, zzaq zzaqVar) {
        this.zza = zzaqVar;
    }

    @Override // com.google.android.gms.awareness.snapshot.LocationResult
    public final Location getLocation() {
        zzz zzzVarZza = this.zza.zza();
        if (zzzVarZza == null) {
            return null;
        }
        return zzzVarZza.zza();
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zza.getStatus();
    }
}
