package com.gamelumi.sdk.mvp.model;

/* JADX INFO: loaded from: classes3.dex */
public class PayParams {
    private String des;
    private String gameName;
    private String id;
    private double payMoney;
    private String sign;
    private String time;
    private String userName;

    public PayParams() {
    }

    public PayParams(String str, String str2, String str3, String str4, String str5, double d, String str6) {
        this.id = str;
        this.time = str2;
        this.userName = str3;
        this.des = str4;
        this.sign = str5;
        this.payMoney = d;
        this.gameName = str6;
    }

    public String toString() {
        return "PayParams{id='" + this.id + "', time='" + this.time + "', userName='" + this.userName + "', des='" + this.des + "', sign='" + this.sign + "', payMoney=" + this.payMoney + ", gameName='" + this.gameName + "'}";
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getTime() {
        return this.time;
    }

    public void setTime(String str) {
        this.time = str;
    }

    public String getUserName() {
        return this.userName;
    }

    public void setUserName(String str) {
        this.userName = str;
    }

    public String getDes() {
        return this.des;
    }

    public void setDes(String str) {
        this.des = str;
    }

    public String getSign() {
        return this.sign;
    }

    public void setSign(String str) {
        this.sign = str;
    }

    public double getPayMoney() {
        return this.payMoney;
    }

    public void setPayMoney(double d) {
        this.payMoney = d;
    }

    public String getGameName() {
        return this.gameName;
    }

    public void setGameName(String str) {
        this.gameName = str;
    }
}
