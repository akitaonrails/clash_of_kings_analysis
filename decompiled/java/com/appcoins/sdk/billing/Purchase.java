package com.appcoins.sdk.billing;

/* JADX INFO: loaded from: classes.dex */
public class Purchase {
    private final String developerPayload;
    private final boolean isAutoRenewing;
    private final String itemType;
    private final String orderId;
    private final String originalJson;
    private final String packageName;
    private final int purchaseState;
    private final long purchaseTime;
    private final byte[] signature;
    private final String sku;
    private final String token;

    public Purchase(String orderId, String itemType, String originalJson, byte[] signature, long purchaseTime, int purchaseState, String developerPayload, String token, String packageName, String sku, boolean isAutoRenewing) {
        this.itemType = itemType;
        this.orderId = orderId;
        this.packageName = packageName;
        this.sku = sku;
        this.purchaseTime = purchaseTime;
        this.purchaseState = purchaseState;
        this.developerPayload = developerPayload;
        this.token = token;
        this.originalJson = originalJson;
        this.signature = signature;
        this.isAutoRenewing = isAutoRenewing;
    }

    public String getItemType() {
        return this.itemType;
    }

    public String getOrderId() {
        return this.orderId;
    }

    public String getPackageName() {
        return this.packageName;
    }

    public String getSku() {
        return this.sku;
    }

    public long getPurchaseTime() {
        return this.purchaseTime;
    }

    public int getPurchaseState() {
        return this.purchaseState;
    }

    public String getDeveloperPayload() {
        return this.developerPayload;
    }

    public String getToken() {
        return this.token;
    }

    public String getOriginalJson() {
        return this.originalJson;
    }

    public byte[] getSignature() {
        return this.signature;
    }

    public boolean isAutoRenewing() {
        return this.isAutoRenewing;
    }
}
