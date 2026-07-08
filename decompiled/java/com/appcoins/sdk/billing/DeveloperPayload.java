package com.appcoins.sdk.billing;

import java.io.Serializable;

/* JADX INFO: loaded from: classes.dex */
public class DeveloperPayload implements Serializable {
    private final String developerPayload;
    private final String orderReference;
    private final String origin;
    private final String rawPayload;

    public DeveloperPayload(String rawPayload, String developerPayload, String orderReference, String origin) {
        this.rawPayload = rawPayload;
        this.developerPayload = developerPayload;
        this.orderReference = orderReference;
        this.origin = origin;
    }

    public String getRawPayload() {
        return this.rawPayload;
    }

    public String getDeveloperPayload() {
        return this.developerPayload;
    }

    public String getOrderReference() {
        return this.orderReference;
    }

    public String getOrigin() {
        return this.origin;
    }
}
