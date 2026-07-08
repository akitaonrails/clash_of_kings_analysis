package com.elex.chatservice.chatui.mamager.model;

/* JADX INFO: loaded from: classes.dex */
public class RedPackagePayItemResult {
    public static final int STATUS_FAILED = 1;
    public static final int STATUS_SUCCESS = 0;
    private String errorMsg;
    private int gold;
    private String itemId;
    private String orderId;
    private int status;

    public String getItemId() {
        return this.itemId;
    }

    public void setItemId(String str) {
        this.itemId = str;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    public String getErrorMsg() {
        return this.errorMsg;
    }

    public void setErrorMsg(String str) {
        this.errorMsg = str;
    }

    public String getOrderId() {
        return this.orderId;
    }

    public void setOrderId(String str) {
        this.orderId = str;
    }

    public int getGold() {
        return this.gold;
    }

    public void setGold(int i) {
        this.gold = i;
    }
}
