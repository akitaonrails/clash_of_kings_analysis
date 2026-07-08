package com.ksyun.ks3.auth;

/* JADX INFO: loaded from: classes5.dex */
public enum AuthEventCode {
    Success,
    Failure;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static AuthEventCode[] valuesCustom() {
        AuthEventCode[] authEventCodeArrValuesCustom = values();
        int length = authEventCodeArrValuesCustom.length;
        AuthEventCode[] authEventCodeArr = new AuthEventCode[length];
        System.arraycopy(authEventCodeArrValuesCustom, 0, authEventCodeArr, 0, length);
        return authEventCodeArr;
    }
}
