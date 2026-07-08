package com.google.android.gms.maps;

import android.location.Location;

/* JADX INFO: compiled from: com.google.android.gms:play-services-maps@@18.1.0 */
/* JADX INFO: loaded from: classes4.dex */
public interface LocationSource {

    /* JADX INFO: compiled from: com.google.android.gms:play-services-maps@@18.1.0 */
    public interface OnLocationChangedListener {
        void onLocationChanged(Location location);
    }

    void activate(OnLocationChangedListener onLocationChangedListener);

    void deactivate();
}
