package com.appcoins.sdk.billing.service;

import com.appcoins.sdk.billing.oemid.OemIdExtractor;
import com.appcoins.sdk.core.logger.Logger;

/* JADX INFO: loaded from: classes.dex */
public class OemIdExtractorService {
    private final OemIdExtractor extractorV1;
    private final OemIdExtractor extractorV2;

    public OemIdExtractorService(OemIdExtractor extractorV1, OemIdExtractor extractorV2) {
        this.extractorV1 = extractorV1;
        this.extractorV2 = extractorV2;
    }

    public String extractOemId(String packageName) {
        String strExtract = this.extractorV2.extract(packageName);
        if (strExtract == null || strExtract.isEmpty()) {
            strExtract = this.extractorV1.extract(packageName);
        }
        Logger.logDebug("Extracted OemId -> " + strExtract);
        return strExtract;
    }
}
