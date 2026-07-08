package com.google.android.gms.awareness;

import com.google.android.gms.awareness.snapshot.BeaconStateResult;
import com.google.android.gms.awareness.snapshot.DetectedActivityResult;
import com.google.android.gms.awareness.snapshot.HeadphoneStateResult;
import com.google.android.gms.awareness.snapshot.LocationResult;
import com.google.android.gms.awareness.snapshot.TimeIntervalsResult;
import com.google.android.gms.awareness.state.BeaconState;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.PendingResult;
import java.util.Collection;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
@Deprecated
public interface SnapshotApi {
    @Deprecated
    PendingResult<BeaconStateResult> getBeaconState(GoogleApiClient googleApiClient, Collection<BeaconState.TypeFilter> collection);

    @Deprecated
    PendingResult<BeaconStateResult> getBeaconState(GoogleApiClient googleApiClient, BeaconState.TypeFilter... typeFilterArr);

    @Deprecated
    PendingResult<DetectedActivityResult> getDetectedActivity(GoogleApiClient googleApiClient);

    @Deprecated
    PendingResult<HeadphoneStateResult> getHeadphoneState(GoogleApiClient googleApiClient);

    @Deprecated
    PendingResult<LocationResult> getLocation(GoogleApiClient googleApiClient);

    @Deprecated
    PendingResult<TimeIntervalsResult> getTimeIntervals(GoogleApiClient googleApiClient);
}
