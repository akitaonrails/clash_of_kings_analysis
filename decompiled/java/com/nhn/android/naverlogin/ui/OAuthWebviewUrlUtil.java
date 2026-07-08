package com.nhn.android.naverlogin.ui;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.amazon.identity.auth.map.device.token.Token;
import com.nhn.android.naverlogin.OAuthLoginDefine;
import com.nhn.android.naverlogin.data.OAuthLoginData;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.URLDecoder;
import java.util.HashMap;
import java.util.Map;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/ui/OAuthWebviewUrlUtil.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class OAuthWebviewUrlUtil {
    public static final String FINAL_URL = "http://nid.naver.com/com.nhn.login_global/inweb/finish";
    public static final String FINAL_URL_HTTPS = "https://nid.naver.com/com.nhn.login_global/inweb/finish";
    private static final String TAG = "NaverLoginOAuth|OAuthWebvewUrlUtil";

    private static Map<String, String> getQueryMapFromUrl(String str) {
        if (str.contains("?")) {
            str = str.split("\\?")[1];
        }
        return getQueryMap(str);
    }

    private static Map<String, String> getQueryMap(String str) {
        if (str == null) {
            return null;
        }
        String[] strArrSplit = str.split("&");
        HashMap map = new HashMap();
        for (String str2 : strArrSplit) {
            String[] strArrSplit2 = str2.split("=");
            if (strArrSplit2.length == 2) {
                map.put(strArrSplit2[0], strArrSplit2[1]);
            } else if (strArrSplit2.length == 1) {
                map.put(strArrSplit2[0], "");
            }
        }
        return map;
    }

    public static boolean isErrorResultNaverTokenInvalid(Context context, String str, String str2, OAuthLoginData oAuthLoginData) {
        Map<String, String> queryMapFromUrl;
        try {
            if (!TextUtils.isEmpty(str) && !str.startsWith("https://nid.naver.com/")) {
                if (!OAuthLoginDefine.DEVELOPER_VERSION) {
                    return false;
                }
                Log.d(TAG, "isErrorResultNaverTokenInvalid - pre url is not naver.com");
                return false;
            }
            try {
                queryMapFromUrl = getQueryMap(new URL(str2).getQuery());
            } catch (Exception unused) {
                queryMapFromUrl = getQueryMapFromUrl(str2);
            }
            return queryMapFromUrl != null && queryMapFromUrl.containsKey("error") && queryMapFromUrl.containsKey("error_description") && queryMapFromUrl.get("error").equalsIgnoreCase("invalid_request") && queryMapFromUrl.get("error_description").contains(Token.KEY_TOKEN) && queryMapFromUrl.get("error_description").contains("invalid");
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private static String getDecodedString(String str) {
        String strDecode;
        if (TextUtils.isEmpty(str)) {
            return str;
        }
        try {
            strDecode = URLDecoder.decode(str, "UTF-8");
        } catch (Exception unused) {
            strDecode = "";
        }
        return (TextUtils.isEmpty(strDecode) || strDecode.equalsIgnoreCase(str)) ? str : strDecode;
    }

    /* JADX WARN: Removed duplicated region for block: B:62:0x00fd A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static boolean returnWhenAuthorizationDone(android.content.Context r10, java.lang.String r11, java.lang.String r12, com.nhn.android.naverlogin.data.OAuthLoginData r13) {
        /*
            Method dump skipped, instruction units count: 343
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.nhn.android.naverlogin.ui.OAuthWebviewUrlUtil.returnWhenAuthorizationDone(android.content.Context, java.lang.String, java.lang.String, com.nhn.android.naverlogin.data.OAuthLoginData):boolean");
    }

    public static boolean isFinalUrl(boolean z, String str, String str2) {
        if (str2 == null) {
            return false;
        }
        if (str2.equalsIgnoreCase(FINAL_URL) || str2.equalsIgnoreCase(FINAL_URL_HTTPS) || str2.equalsIgnoreCase("http://m.naver.com/") || str2.equalsIgnoreCase("http://m.naver.com")) {
            return true;
        }
        if (z && str2.startsWith("https://nid.naver.com/nidlogin.login?svctype=262144")) {
            return true;
        }
        return !z && ((str.startsWith("https://nid.naver.com/mobile/user/help/sleepId.nhn?m=viewSleepId&token_help=") && str2.startsWith("https://nid.naver.com/nidlogin.login?svctype=262144")) || ((str.startsWith("https://nid.naver.com/mobile/user/global/idSafetyRelease.nhn?") && str2.startsWith("https://nid.naver.com/nidlogin.login?svctype=262144")) || (str.startsWith("https://nid.naver.com/mobile/user/help/idSafetyRelease.nhn?") && str2.startsWith("https://nid.naver.com/nidlogin.login?svctype=262144"))));
    }

    public static void processCallbackUrl(Context context, String str, OAuthLoginData oAuthLoginData) throws MalformedURLException {
        Map<String, String> queryMapFromUrl;
        try {
            queryMapFromUrl = getQueryMap(new URL(str).getQuery());
        } catch (Exception unused) {
            queryMapFromUrl = getQueryMapFromUrl(str);
        }
        oAuthLoginData.setMiddleResult(queryMapFromUrl.get(AuthorizationResponseParser.CODE), queryMapFromUrl.get("state"), queryMapFromUrl.get("error"), getDecodedString(queryMapFromUrl.get("error_description")));
    }
}
