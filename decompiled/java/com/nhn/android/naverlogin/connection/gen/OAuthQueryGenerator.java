package com.nhn.android.naverlogin.connection.gen;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.facebook.internal.ServerProtocol;
import com.twitter.sdk.android.core.internal.oauth.OAuthConstants;
import java.util.HashMap;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/connection/gen/OAuthQueryGenerator.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class OAuthQueryGenerator extends CommonLoginQuery {
    private static final String OAUTH_REQUEST_ACCESS_TOKEN_URL = "https://nid.naver.com/oauth2.0/token?";
    private static final String OAUTH_REQUEST_AUTH_URL = "https://nid.naver.com/oauth2.0/authorize?";
    private static final String TAG = "NaverLoginOAuth|OAuthQueryGenerator";

    public String generateRequestInitUrl(String str, String str2, String str3, String str4) {
        return generateRequestInitUrl(str, str2, str3, str4, null);
    }

    public String generateRequestInitUrl(String str, String str2, String str3, String str4, String str5) {
        HashMap map = new HashMap();
        map.put("client_id", str);
        map.put(ServerProtocol.DIALOG_PARAM_RESPONSE_TYPE, AuthorizationResponseParser.CODE);
        map.put("inapp_view", "true");
        map.put("oauth_os", "android");
        map.put("locale", str4);
        if (str5 != null) {
            map.put("network", str5);
        }
        map.put("redirect_uri", str3);
        map.put("state", str2);
        return String.format("%s%s", OAUTH_REQUEST_AUTH_URL, getQueryParameter(map));
    }

    public String generateRequestAccessTokenUrl(String str, String str2, String str3, String str4, String str5) {
        HashMap map = new HashMap();
        map.put("client_id", str);
        map.put("client_secret", str2);
        map.put(OAuthConstants.PARAM_GRANT_TYPE, "authorization_code");
        map.put("state", str3);
        map.put(AuthorizationResponseParser.CODE, str4);
        map.put("oauth_os", "android");
        map.put("locale", str5);
        return String.format("%s%s", OAUTH_REQUEST_ACCESS_TOKEN_URL, getQueryParameter(map));
    }

    public String generateRequestRefreshAccessTokenUrl(String str, String str2, String str3, String str4) {
        HashMap map = new HashMap();
        map.put("client_id", str);
        map.put("client_secret", str2);
        map.put(OAuthConstants.PARAM_GRANT_TYPE, "refresh_token");
        map.put("refresh_token", str3);
        map.put("oauth_os", "android");
        map.put("locale", str4);
        return String.format("%s%s", OAUTH_REQUEST_ACCESS_TOKEN_URL, getQueryParameter(map));
    }

    public String generateRequestDeleteAccessTokenUrl(String str, String str2, String str3, String str4) {
        HashMap map = new HashMap();
        map.put("client_id", str);
        map.put("client_secret", str2);
        map.put(OAuthConstants.PARAM_GRANT_TYPE, "delete");
        map.put("access_token", str3);
        map.put("service_provider", "NAVER");
        map.put("oauth_os", "android");
        map.put("locale", str4);
        return String.format("%s%s", OAUTH_REQUEST_ACCESS_TOKEN_URL, getQueryParameter(map));
    }
}
