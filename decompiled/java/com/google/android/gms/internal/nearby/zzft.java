package com.google.android.gms.internal.nearby;

import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzft extends zzgp {
    final /* synthetic */ zzla zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzft(zzfx zzfxVar, zzla zzlaVar) {
        super(null);
        this.zza = zzlaVar;
    }

    @Override // com.google.android.gms.common.api.internal.ListenerHolder.Notifier
    public final /* bridge */ /* synthetic */ void notifyListener(Object obj) {
        ((ConnectionLifecycleCallback) obj).onDisconnected(this.zza.zza());
    }
}
