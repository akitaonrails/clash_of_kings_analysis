package com.google.android.gms.internal.nearby;

import com.google.android.gms.nearby.uwb.RangingSessionCallback;
import com.google.android.gms.nearby.uwb.UwbDevice;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrq extends zznp {
    final /* synthetic */ zzpq zza;
    final /* synthetic */ zzrr zzb;

    zzrq(zzrr zzrrVar, zzpq zzpqVar) {
        this.zzb = zzrrVar;
        this.zza = zzpqVar;
    }

    @Override // com.google.android.gms.common.api.internal.ListenerHolder.Notifier
    public final /* bridge */ /* synthetic */ void notifyListener(Object obj) {
        zzrr zzrrVar = this.zzb;
        ((RangingSessionCallback) obj).onRangingSuspended(UwbDevice.createForAddress(this.zza.zzb().zza().zzb()), this.zza.zza());
    }

    @Override // com.google.android.gms.internal.nearby.zznp, com.google.android.gms.common.api.internal.ListenerHolder.Notifier
    public final void onNotifyListenerFailed() {
        this.zzb.zzc.onRangingSuspended(UwbDevice.createForAddress(this.zza.zzb().zza().zzb()), this.zza.zza());
    }
}
