package com.google.android.gms.internal.fitness;

import com.google.android.gms.fitness.result.GoalsResult;

/* JADX INFO: compiled from: com.google.android.gms:play-services-fitness@@21.1.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdf extends zzbv {
    final /* synthetic */ zzdg zza;

    zzdf(zzdg zzdgVar) {
        this.zza = zzdgVar;
    }

    @Override // com.google.android.gms.internal.fitness.zzbw
    public final void zzd(GoalsResult goalsResult) {
        this.zza.setResult(goalsResult);
    }
}
