package com.nhn.android.naverlogin.data;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/data/OAuthLoginState.class
 */
/* JADX INFO: loaded from: classes5.dex */
public enum OAuthLoginState {
    NEED_INIT,
    NEED_LOGIN,
    NEED_REFRESH_TOKEN,
    OK;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static OAuthLoginState[] valuesCustom() {
        OAuthLoginState[] oAuthLoginStateArrValuesCustom = values();
        int length = oAuthLoginStateArrValuesCustom.length;
        OAuthLoginState[] oAuthLoginStateArr = new OAuthLoginState[length];
        System.arraycopy(oAuthLoginStateArrValuesCustom, 0, oAuthLoginStateArr, 0, length);
        return oAuthLoginStateArr;
    }
}
