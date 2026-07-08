package com.google.android.gms.internal.panorama;

import android.content.Intent;
import com.google.android.gms.common.api.Status;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.panorama.PanoramaApi;

/* JADX INFO: loaded from: classes4.dex */
final class zzq implements PanoramaApi.PanoramaResult {
    private final Status mStatus;
    private final Intent zzi;

    public zzq(Status status, Intent intent) {
        this.mStatus = (Status) Preconditions.checkNotNull(status);
        this.zzi = intent;
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.mStatus;
    }

    @Override // com.google.android.gms.panorama.PanoramaApi.PanoramaResult
    public final Intent getViewerIntent() {
        return this.zzi;
    }
}
