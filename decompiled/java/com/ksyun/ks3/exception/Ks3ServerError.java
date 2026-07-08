package com.ksyun.ks3.exception;

/* JADX INFO: loaded from: classes5.dex */
public class Ks3ServerError {
    private String serverErrorCode;
    private String serverErrorMessage;
    private String serverErrorRequsetId;
    private String serverErrorResource;

    public String getServerErrorCode() {
        return this.serverErrorCode;
    }

    public void setServerErrorCode(String str) {
        this.serverErrorCode = str;
    }

    public String getServerErrorMessage() {
        return this.serverErrorMessage;
    }

    public void setServerErrorMessage(String str) {
        this.serverErrorMessage = str;
    }

    public String getServerErrorResource() {
        return this.serverErrorResource;
    }

    public void setServerErrorResource(String str) {
        this.serverErrorResource = str;
    }

    public String getServerErrorRequsetId() {
        return this.serverErrorRequsetId;
    }

    public void setServerErrorRequsetId(String str) {
        this.serverErrorRequsetId = str;
    }
}
