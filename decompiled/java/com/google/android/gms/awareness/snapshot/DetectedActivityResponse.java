package com.google.android.gms.awareness.snapshot;

import com.google.android.gms.common.api.Response;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.location.ActivityRecognitionResult;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public class DetectedActivityResponse extends Response<DetectedActivityResult> {
    public ActivityRecognitionResult getActivityRecognitionResult() {
        return (ActivityRecognitionResult) Preconditions.checkNotNull(getResult().getActivityRecognitionResult());
    }
}
