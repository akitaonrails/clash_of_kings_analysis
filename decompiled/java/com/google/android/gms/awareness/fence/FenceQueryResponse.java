package com.google.android.gms.awareness.fence;

import com.google.android.gms.common.api.Response;
import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public class FenceQueryResponse extends Response<FenceQueryResult> {
    public FenceStateMap getFenceStateMap() {
        return (FenceStateMap) Preconditions.checkNotNull(getResult().getFenceStateMap());
    }
}
