package com.appcoins.sdk.billing.utils;

import com.appcoins.sdk.billing.ResponseCode;

/* JADX INFO: loaded from: classes.dex */
public class ServiceUtils {
    public static boolean isSuccess(int code) {
        return code >= 200 && code < 300;
    }

    public static ResponseCode responseCodeFromNetworkResponseCode(int networkResponseCode) {
        return isSuccess(networkResponseCode) ? ResponseCode.OK : ResponseCode.ERROR;
    }
}
