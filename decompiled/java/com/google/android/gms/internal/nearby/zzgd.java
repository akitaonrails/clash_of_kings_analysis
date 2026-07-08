package com.google.android.gms.internal.nearby;

import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzgd extends zzgp {
    final /* synthetic */ zzle zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzgd(zzgg zzggVar, zzle zzleVar) {
        super(null);
        this.zza = zzleVar;
    }

    @Override // com.google.android.gms.common.api.internal.ListenerHolder.Notifier
    public final /* bridge */ /* synthetic */ void notifyListener(Object obj) {
        EndpointDiscoveryCallback endpointDiscoveryCallback = (EndpointDiscoveryCallback) obj;
        if (zzgg.zzg(this.zza)) {
            com.google.android.gms.nearby.connection.zzl zzlVar = new com.google.android.gms.nearby.connection.zzl();
            zzlVar.zzd(this.zza.zzd());
            zzlVar.zza(this.zza.zza());
            endpointDiscoveryCallback.onEndpointFound("__UNRECOGNIZED_BLUETOOTH_DEVICE__", zzlVar.zze());
            return;
        }
        String strZzb = this.zza.zzb();
        com.google.android.gms.nearby.connection.zzl zzlVar2 = new com.google.android.gms.nearby.connection.zzl();
        zzlVar2.zzd(this.zza.zzd());
        zzlVar2.zzc(this.zza.zzc());
        zzlVar2.zzb(this.zza.zze());
        endpointDiscoveryCallback.onEndpointFound(strZzb, zzlVar2.zze());
    }
}
