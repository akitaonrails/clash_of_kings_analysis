package com.hcg.catappultpaysdk.db.model;

/* JADX INFO: loaded from: classes5.dex */
public class LocalOrder {
    private String developerPayload;
    private int id;
    private String itemType;
    private String localOrderId;
    private int orderState;
    private String purchaseOrderId;
    private String purchaseState;
    private String purchaseToken;
    private String sku;

    public int getId() {
        return this.id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public LocalOrder(int id, String localOrderId, int orderState, String purchaseOrderId, String purchaseState, String purchaseToken, String itemType, String developerPayload, String sku) {
        this.id = id;
        this.localOrderId = localOrderId;
        this.orderState = orderState;
        this.purchaseOrderId = purchaseOrderId;
        this.purchaseState = purchaseState;
        this.purchaseToken = purchaseToken;
        this.itemType = itemType;
        this.developerPayload = developerPayload;
        this.sku = sku;
    }

    public String getSku() {
        return this.sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public LocalOrder(String localOrderId, int orderState, String purchaseOrderId, String purchaseState, String purchaseToken, String itemType, String developerPayload, String sku) {
        this.localOrderId = localOrderId;
        this.orderState = orderState;
        this.purchaseOrderId = purchaseOrderId;
        this.purchaseState = purchaseState;
        this.purchaseToken = purchaseToken;
        this.itemType = itemType;
        this.developerPayload = developerPayload;
        this.sku = sku;
    }

    public String getLocalOrderId() {
        return this.localOrderId;
    }

    public void setLocalOrderId(String localOrderId) {
        this.localOrderId = localOrderId;
    }

    public int getOrderState() {
        return this.orderState;
    }

    public void setOrderState(int orderState) {
        this.orderState = orderState;
    }

    public String getPurchaseOrderId() {
        return this.purchaseOrderId;
    }

    public void setPurchaseOrderId(String purchaseOrderId) {
        this.purchaseOrderId = purchaseOrderId;
    }

    public String getPurchaseState() {
        return this.purchaseState;
    }

    public void setPurchaseState(String purchaseState) {
        this.purchaseState = purchaseState;
    }

    public String getPurchaseToken() {
        return this.purchaseToken;
    }

    public void setPurchaseToken(String purchaseToken) {
        this.purchaseToken = purchaseToken;
    }

    public String getItemType() {
        return this.itemType;
    }

    public void setItemType(String itemType) {
        this.itemType = itemType;
    }

    public String getDeveloperPayload() {
        return this.developerPayload;
    }

    public void setDeveloperPayload(String developerPayload) {
        this.developerPayload = developerPayload;
    }
}
