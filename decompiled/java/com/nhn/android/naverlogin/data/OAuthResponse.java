package com.nhn.android.naverlogin.data;

import android.text.TextUtils;
import com.amazon.identity.auth.device.endpoint.AbstractJSONTokenResponse;
import java.util.Map;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/data/OAuthResponse.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class OAuthResponse {
    private String mAccessToken;
    private OAuthErrorCode mErrorCode;
    private String mErrorDescription;
    private long mExpiresIn;
    private String mRefreshToken;
    private String mResultValue;
    private String mTokenType;

    public OAuthResponse(Map<String, String> map) {
        this.mAccessToken = map.get("access_token");
        this.mRefreshToken = map.get("refresh_token");
        this.mTokenType = map.get(AbstractJSONTokenResponse.TOKEN_TYPE);
        try {
            this.mExpiresIn = Long.parseLong(map.get("expires_in"));
        } catch (Exception unused) {
            this.mExpiresIn = 3600L;
        }
        this.mErrorCode = OAuthErrorCode.fromString(map.get("error"));
        this.mErrorDescription = map.get("error_description");
        this.mResultValue = map.get("result");
    }

    public OAuthResponse(OAuthErrorCode oAuthErrorCode) {
        this.mErrorCode = oAuthErrorCode;
        this.mErrorDescription = oAuthErrorCode.getDesc();
    }

    public OAuthResponse(OAuthErrorCode oAuthErrorCode, String str) {
        this.mErrorCode = oAuthErrorCode;
        this.mErrorDescription = str;
    }

    public String getAccessToken() {
        return this.mAccessToken;
    }

    public String getRefreshToken() {
        return this.mRefreshToken;
    }

    public long getExpiresIn() {
        return this.mExpiresIn;
    }

    public String getTokenType() {
        return this.mTokenType;
    }

    public OAuthErrorCode getErrorCode() {
        return this.mErrorCode;
    }

    public String getErrorDesc() {
        return this.mErrorDescription;
    }

    public String getResultValue() {
        return this.mResultValue;
    }

    public boolean isSuccess() {
        return TextUtils.isEmpty(this.mErrorCode.getCode()) && !TextUtils.isEmpty(this.mAccessToken);
    }
}
