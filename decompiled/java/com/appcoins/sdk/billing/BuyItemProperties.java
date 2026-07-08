package com.appcoins.sdk.billing;

import java.io.Serializable;

/* JADX INFO: loaded from: classes.dex */
public class BuyItemProperties implements Serializable {
    private final int apiVersion;
    private final DeveloperPayload developerPayload;
    private final String packageName;
    private final String sku;
    private final SkuDetails skuDetails;
    private final String type;

    public BuyItemProperties(int apiVersion, String packageName, String sku, String type, DeveloperPayload developerPayload, SkuDetails skuDetails) {
        this.apiVersion = apiVersion;
        this.packageName = packageName;
        this.sku = sku;
        this.type = type;
        this.developerPayload = developerPayload;
        this.skuDetails = skuDetails;
    }

    public DeveloperPayload getDeveloperPayload() {
        return this.developerPayload;
    }

    public int getApiVersion() {
        return this.apiVersion;
    }

    public String getPackageName() {
        return this.packageName;
    }

    public String getSku() {
        return this.sku;
    }

    public String getType() {
        return this.type;
    }

    public SkuDetails getSkuDetails() {
        return this.skuDetails;
    }

    public BillingFlowParams toBillingFlowParams() {
        return new BillingFlowParams(this.sku, this.type, this.developerPayload.getOrderReference(), this.developerPayload.getDeveloperPayload(), this.developerPayload.getOrigin());
    }
}
