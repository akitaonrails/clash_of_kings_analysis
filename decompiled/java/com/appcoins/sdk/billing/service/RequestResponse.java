package com.appcoins.sdk.billing.service;

/* JADX INFO: loaded from: classes.dex */
public class RequestResponse {
    private final Exception exception;
    private final String response;
    private final int responseCode;

    public RequestResponse(int responseCode, String response, Exception exception) {
        this.responseCode = responseCode;
        this.response = response;
        this.exception = exception;
    }

    public int getResponseCode() {
        return this.responseCode;
    }

    public String getResponse() {
        return this.response;
    }

    public Exception getException() {
        return this.exception;
    }
}
