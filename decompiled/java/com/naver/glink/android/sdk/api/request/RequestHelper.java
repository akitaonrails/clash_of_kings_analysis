package com.naver.glink.android.sdk.api.request;

import com.naver.glink.android.sdk.c;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.Locale;
import java.util.Map;
import java.util.TimeZone;
import kotlin.text.Typography;

/* JADX INFO: loaded from: classes5.dex */
public class RequestHelper {
    public static String getUserAgent() {
        return String.format("%s  NAVER(client; glink; 100; %s)", System.getProperty("http.agent"), c.d().f129a);
    }

    public static String makeQueryString(Map<String, String> map) {
        if (map == null) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        try {
            for (Map.Entry<String, String> entry : map.entrySet()) {
                if (sb.length() > 0) {
                    sb.append(Typography.amp);
                }
                sb.append(URLEncoder.encode(entry.getKey(), "UTF-8"));
                sb.append('=');
                sb.append(URLEncoder.encode(entry.getValue(), "UTF-8"));
            }
            return sb.toString();
        } catch (UnsupportedEncodingException e) {
            throw new RuntimeException("Encoding not supported: UTF-8", e);
        }
    }

    public static String getTimeZoneId() {
        TimeZone timeZone = TimeZone.getDefault();
        if (timeZone == null) {
            return null;
        }
        return timeZone.getID();
    }

    public static String getSystemLangCode() {
        Locale locale = Locale.getDefault();
        if (locale == null) {
            return "";
        }
        if ("zh".equals(locale.getLanguage())) {
            return "zh_" + locale.getCountry();
        }
        return locale.getLanguage();
    }
}
