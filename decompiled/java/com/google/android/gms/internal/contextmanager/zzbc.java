package com.google.android.gms.internal.contextmanager;

import android.os.RemoteException;
import com.google.android.gms.awareness.fence.FenceQueryRequest;
import com.google.android.gms.common.api.Api;
import com.google.android.gms.common.api.GoogleApiClient;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbc extends zzcf {
    final /* synthetic */ FenceQueryRequest zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzbc(zzbd zzbdVar, GoogleApiClient googleApiClient, FenceQueryRequest fenceQueryRequest) {
        super(googleApiClient);
        this.zza = fenceQueryRequest;
    }

    @Override // com.google.android.gms.common.api.internal.BaseImplementation.ApiMethodImpl
    protected final /* bridge */ /* synthetic */ void doExecute(Api.AnyClient anyClient) throws RemoteException {
        ((zzcj) anyClient).zzq(this, (zzbm) this.zza);
    }
}
