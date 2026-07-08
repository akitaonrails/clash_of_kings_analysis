package net.util;

import android.content.Context;
import android.content.res.Configuration;
import android.os.Build;
import com.google.common.base.Ascii;
import com.naver.glink.android.sdk.ChannelCodes;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public class LanguageMapperCompat {
    private static final Set<String> SUPPORTED_LANGS = new HashSet(Arrays.asList("zh-Hans", "zh-Hant", "en", "ar", ChannelCodes.KOREAN, ChannelCodes.JAPANESE, ChannelCodes.THAI, ChannelCodes.RUSSIAN, ChannelCodes.GERMAN, "fr", ChannelCodes.TURKISH, ChannelCodes.ITALIAN, "id", ChannelCodes.PORTUGUESE, ChannelCodes.SPANISH, "ms", "pl", ChannelCodes.VIETNAMESE, "nl"));

    public static String getServerLanguage(Context context) {
        String strMapToSupportedLanguage = mapToSupportedLanguage(getSystemLocale(context));
        return !SUPPORTED_LANGS.contains(strMapToSupportedLanguage) ? "en" : strMapToSupportedLanguage;
    }

    private static Locale getSystemLocale(Context context) {
        Configuration configuration = context.getResources().getConfiguration();
        if (Build.VERSION.SDK_INT >= 24) {
            return configuration.getLocales().get(0);
        }
        return configuration.locale;
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    private static String mapToSupportedLanguage(Locale locale) {
        String script;
        String str;
        if (locale == null) {
            return "en";
        }
        String strSafeLower = safeLower(locale.getLanguage());
        String strSafeUpper = safeUpper(locale.getCountry());
        try {
            script = locale.getScript();
        } catch (Throwable unused) {
            script = "";
        }
        strSafeLower.hashCode();
        int iHashCode = strSafeLower.hashCode();
        String str2 = script;
        String str3 = ChannelCodes.SPANISH;
        switch (iHashCode) {
            case 3121:
                str = ChannelCodes.GERMAN;
                if (strSafeLower.equals("ar")) {
                    b = 0;
                }
                break;
            case 3201:
                str = ChannelCodes.GERMAN;
                if (strSafeLower.equals(str)) {
                    b = 1;
                }
                break;
            case 3246:
                b = strSafeLower.equals(str3) ? (byte) 2 : (byte) -1;
                str3 = str3;
                str = ChannelCodes.GERMAN;
                break;
            case 3276:
                if (strSafeLower.equals("fr")) {
                    b = 3;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3355:
                if (strSafeLower.equals("id")) {
                    b = 4;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3365:
                if (strSafeLower.equals("in")) {
                    b = 5;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3371:
                if (strSafeLower.equals(ChannelCodes.ITALIAN)) {
                    b = 6;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3383:
                if (strSafeLower.equals(ChannelCodes.JAPANESE)) {
                    b = 7;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3428:
                if (strSafeLower.equals(ChannelCodes.KOREAN)) {
                    b = 8;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3494:
                if (strSafeLower.equals("ms")) {
                    b = 9;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3518:
                if (strSafeLower.equals("nl")) {
                    b = 10;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3580:
                if (strSafeLower.equals("pl")) {
                    b = 11;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3588:
                if (strSafeLower.equals(ChannelCodes.PORTUGUESE)) {
                    b = 12;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3651:
                if (strSafeLower.equals(ChannelCodes.RUSSIAN)) {
                    b = 13;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3700:
                if (strSafeLower.equals(ChannelCodes.THAI)) {
                    b = 14;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3710:
                if (strSafeLower.equals(ChannelCodes.TURKISH)) {
                    b = Ascii.SI;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3763:
                if (strSafeLower.equals(ChannelCodes.VIETNAMESE)) {
                    b = Ascii.DLE;
                }
                str = ChannelCodes.GERMAN;
                break;
            case 3886:
                if (strSafeLower.equals("zh")) {
                    b = 17;
                }
                str = ChannelCodes.GERMAN;
                break;
            default:
                str = ChannelCodes.GERMAN;
                break;
        }
        switch (b) {
            case 17:
                if (!"Hant".equalsIgnoreCase(str2)) {
                    if (!"Hans".equalsIgnoreCase(str2)) {
                        if ("TW".equals(strSafeUpper) || "HK".equals(strSafeUpper) || "MO".equals(strSafeUpper)) {
                        }
                    }
                }
                break;
        }
        return "en";
    }

    private static String safeLower(String str) {
        return str == null ? "" : str.toLowerCase(Locale.US);
    }

    private static String safeUpper(String str) {
        return str == null ? "" : str.toUpperCase(Locale.US);
    }
}
