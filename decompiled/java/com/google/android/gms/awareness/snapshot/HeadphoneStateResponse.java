package com.google.android.gms.awareness.snapshot;

import com.google.android.gms.awareness.state.HeadphoneState;
import com.google.android.gms.common.api.Response;
import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public class HeadphoneStateResponse extends Response<HeadphoneStateResult> {
    public HeadphoneState getHeadphoneState() {
        return (HeadphoneState) Preconditions.checkNotNull(getResult().getHeadphoneState());
    }
}
