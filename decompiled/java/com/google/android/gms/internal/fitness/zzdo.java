package com.google.android.gms.internal.fitness;

import com.google.android.gms.fitness.result.DailyTotalResult;

/* JADX INFO: compiled from: com.google.android.gms:play-services-fitness@@21.1.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdo extends zzbj {
    final /* synthetic */ zzdp zza;

    zzdo(zzdp zzdpVar) {
        this.zza = zzdpVar;
    }

    @Override // com.google.android.gms.internal.fitness.zzbk
    public final void zzd(DailyTotalResult dailyTotalResult) {
        this.zza.setResult(dailyTotalResult);
    }
}
