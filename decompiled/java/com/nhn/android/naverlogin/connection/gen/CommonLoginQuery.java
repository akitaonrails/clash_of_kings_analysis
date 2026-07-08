package com.nhn.android.naverlogin.connection.gen;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.Map;
import java.util.Set;
import org.slf4j.Marker;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/connection/gen/CommonLoginQuery.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class CommonLoginQuery {
    protected final String kUrlRequestLoginKey = "https://nid.naver.com/nidlogin.login?";
    protected final String kUrlRequestLogout = "https://nid.naver.com/nidlogin.logout?";

    private static String percentEncode(String str) throws UnsupportedEncodingException {
        if (str == null) {
            return "";
        }
        return URLEncoder.encode(str, "UTF-8").replace(Marker.ANY_NON_NULL_MARKER, "%20").replace(Marker.ANY_MARKER, "%2A").replace("%7E", "~");
    }

    protected String getQueryParameter(Map<String, String> map) {
        Set<String> setKeySet = map.keySet();
        StringBuilder sb = new StringBuilder("");
        for (String str : setKeySet) {
            String str2 = map.get(str);
            if (str != null && str2 != null) {
                if (sb.length() > 0) {
                    sb.append("&");
                }
                sb.append(str);
                sb.append("=");
                try {
                    sb.append(percentEncode(str2));
                } catch (UnsupportedEncodingException unused) {
                    sb.append(str2);
                }
            }
        }
        return sb.toString();
    }
}
