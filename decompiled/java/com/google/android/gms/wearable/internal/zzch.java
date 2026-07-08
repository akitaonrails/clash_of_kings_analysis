package com.google.android.gms.wearable.internal;

import com.google.android.gms.common.api.Api;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.Status;
import com.google.android.gms.wearable.PutDataRequest;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzch extends zzu {
    final /* synthetic */ PutDataRequest zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzch(zzct zzctVar, GoogleApiClient googleApiClient, PutDataRequest putDataRequest) {
        super(googleApiClient);
        this.zza = putDataRequest;
    }

    @Override // com.google.android.gms.common.api.internal.BasePendingResult
    public final /* synthetic */ Result createFailedResult(Status status) {
        return new zzcq(status, null);
    }

    @Override // com.google.android.gms.common.api.internal.BaseImplementation.ApiMethodImpl
    protected final /* synthetic */ void doExecute(Api.AnyClient anyClient) throws Throwable {
        ((zzim) anyClient).zzv(this, this.zza);
    }
}
