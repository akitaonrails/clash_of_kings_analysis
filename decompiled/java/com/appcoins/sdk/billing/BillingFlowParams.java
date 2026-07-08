package com.appcoins.sdk.billing;

/* JADX INFO: loaded from: classes.dex */
public class BillingFlowParams {
    private final String developerPayload;
    private final String orderReference;
    private final String origin;
    private final String sku;
    private final String skuType;

    public BillingFlowParams(String sku, String skuType, String orderReference, String developerPayload, String origin) {
        this.sku = sku;
        this.skuType = skuType;
        this.orderReference = orderReference;
        this.developerPayload = developerPayload;
        this.origin = origin;
    }

    public String getSku() {
        return this.sku;
    }

    public String getSkuType() {
        return this.skuType;
    }

    public String getOrderReference() {
        return this.orderReference;
    }

    public String getDeveloperPayload() {
        return this.developerPayload;
    }

    public String getOrigin() {
        return this.origin;
    }
}
