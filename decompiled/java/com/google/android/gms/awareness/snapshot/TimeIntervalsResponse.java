package com.google.android.gms.awareness.snapshot;

import com.google.android.gms.awareness.state.TimeIntervals;
import com.google.android.gms.common.api.Response;
import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public class TimeIntervalsResponse extends Response<TimeIntervalsResult> {
    public TimeIntervals getTimeIntervals() {
        return (TimeIntervals) Preconditions.checkNotNull(getResult().getTimeIntervals());
    }
}
