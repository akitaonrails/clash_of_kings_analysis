package com.twitter.sdk.android.core.models;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.google.gson.annotations.SerializedName;

/* JADX INFO: loaded from: classes3.dex */
public class ApiError {

    @SerializedName(AuthorizationResponseParser.CODE)
    public final int code;

    @SerializedName("message")
    public final String message;

    public ApiError(String str, int i) {
        this.message = str;
        this.code = i;
    }
}
