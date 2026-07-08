package com.elex.chatservice.chatui.mamager.model;

import com.google.gson.annotations.SerializedName;

/* JADX INFO: loaded from: classes.dex */
public class RedPackagePayItem {
    private float dollar;

    @SerializedName("gold_doller")
    private int goldDollar;
    private String id;
    private int packetGold;
    private String price;

    @SerializedName("product_id")
    private String productId;

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getPrice() {
        return this.price;
    }

    public void setPrice(String str) {
        this.price = this.price;
    }

    public String getProductId() {
        return this.productId;
    }

    public void setProductId(String str) {
        this.productId = str;
    }

    public int getGoldDollar() {
        return this.goldDollar;
    }

    public void setGoldDollar(int i) {
        this.goldDollar = i;
    }

    public int getPacketGold() {
        return this.packetGold;
    }

    public void setPacketGold(int i) {
        this.packetGold = i;
    }

    public float getDollar() {
        return this.dollar;
    }

    public void setDollar(float f) {
        this.dollar = f;
    }
}
