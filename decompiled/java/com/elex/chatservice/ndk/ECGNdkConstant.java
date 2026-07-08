package com.elex.chatservice.ndk;

/* JADX INFO: loaded from: classes3.dex */
public enum ECGNdkConstant {
    PAY_SUCCESS(0, "paySuccess"),
    PAY_START(1, "payStart"),
    PAY_FAILED(3, "payFailed"),
    PAY_EXCEPTION(4, "payException"),
    PAY_UNKNOW(5, "payUnKnow"),
    PAY_CONSUME(6, "payConsume"),
    PAY_CREATEORDER(7, "payCreateOrder");

    private String action;
    private int code;

    ECGNdkConstant(int i, String str) {
        this.code = i;
        this.action = str;
    }

    public int getCode() {
        return this.code;
    }

    public String getAction() {
        return this.action;
    }
}
