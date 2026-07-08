package com.google.android.gms.internal.instantapps;

import com.google.android.gms.common.api.Status;
import com.google.android.gms.instantapps.LaunchData;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzv extends zzd {
    final /* synthetic */ zzw zza;

    zzv(zzw zzwVar) {
        this.zza = zzwVar;
    }

    @Override // com.google.android.gms.internal.instantapps.zzd, com.google.android.gms.internal.instantapps.zzr
    public final void zzg(Status status, LaunchData launchData) {
        this.zza.setResult(new zzac(status, launchData));
    }
}
