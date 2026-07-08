package com.google.android.gms.internal.panorama;

import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.Status;
import com.google.android.gms.panorama.PanoramaApi;

/* JADX INFO: loaded from: classes4.dex */
abstract class zzm extends zzo<PanoramaApi.PanoramaResult> {
    public zzm(GoogleApiClient googleApiClient) {
        super(googleApiClient);
    }

    @Override // com.google.android.gms.common.api.internal.BasePendingResult
    protected /* synthetic */ Result createFailedResult(Status status) {
        return new zzq(status, null);
    }
}
