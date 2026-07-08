package com.amazon.identity.auth.device.endpoint;

import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public class BackoffException extends IOException {
    private final BackoffInfo mBackoffInfo;
    private final String mErrorMsg;

    public BackoffException(String str, BackoffInfo backoffInfo) {
        super(str);
        this.mErrorMsg = str;
        this.mBackoffInfo = backoffInfo;
    }

    public String getErrorMsg() {
        return this.mErrorMsg;
    }

    public BackoffInfo getBackoffInfo() {
        return this.mBackoffInfo;
    }
}
