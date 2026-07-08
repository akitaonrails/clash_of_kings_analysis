package com.twitter.sdk.android.core.internal;

import android.net.Uri;
import android.os.Build;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.text.Normalizer;
import org.apache.commons.io.IOUtils;

/* JADX INFO: loaded from: classes3.dex */
public class TwitterApi {
    public static final String BASE_HOST = "api.twitter.com";
    public static final String BASE_HOST_URL = "https://api.twitter.com";
    private final String baseHostUrl;

    public TwitterApi() {
        this("https://api.twitter.com");
    }

    public TwitterApi(String str) {
        this.baseHostUrl = str;
    }

    public String getBaseHostUrl() {
        return this.baseHostUrl;
    }

    public Uri.Builder buildUponBaseHostUrl(String... strArr) {
        Uri.Builder builderBuildUpon = Uri.parse(getBaseHostUrl()).buildUpon();
        if (strArr != null) {
            for (String str : strArr) {
                builderBuildUpon.appendPath(str);
            }
        }
        return builderBuildUpon;
    }

    public static String buildUserAgent(String str, String str2) {
        return normalizeString(str + IOUtils.DIR_SEPARATOR_UNIX + str2 + ' ' + Build.MODEL + IOUtils.DIR_SEPARATOR_UNIX + Build.VERSION.RELEASE + " (" + Build.MANUFACTURER + DefaultObjectDumpFormatter.TOKEN_DIVIDER + Build.MODEL + DefaultObjectDumpFormatter.TOKEN_DIVIDER + Build.BRAND + DefaultObjectDumpFormatter.TOKEN_DIVIDER + Build.PRODUCT + ')');
    }

    static String normalizeString(String str) {
        return stripNonAscii(Normalizer.normalize(str, Normalizer.Form.NFD));
    }

    static String stripNonAscii(String str) {
        StringBuilder sb = new StringBuilder(str.length());
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (cCharAt > 31 && cCharAt < 127) {
                sb.append(cCharAt);
            }
        }
        return sb.toString();
    }
}
