package com.amazon.identity.auth.device.utils;

import com.amazon.identity.auth.device.api.authorization.Region;
import com.amazon.identity.auth.map.device.utils.MAPLog;

/* JADX INFO: loaded from: classes.dex */
public abstract class DefaultLibraryInfo {
    private static final String TAG = "com.amazon.identity.auth.device.utils.DefaultLibraryInfo";
    private static Region region = Region.AUTO;

    public static synchronized Region getLibraryRegion() {
        return region;
    }

    public static synchronized void setLibraryRegion(Region region2) {
        region = region2;
        MAPLog.i(TAG, "App Region overwritten : " + region.toString());
    }
}
