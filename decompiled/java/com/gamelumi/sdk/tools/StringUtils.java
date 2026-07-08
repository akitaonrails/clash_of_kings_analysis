package com.gamelumi.sdk.tools;

import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes3.dex */
public class StringUtils {
    private static final Pattern PATTERN_LETTER_NUMER_UNDERLINE = Pattern.compile("^[A-Z_a-z0-9]{1,}$");
    private static final Pattern PATTERN_LETTER_NUMER = Pattern.compile("^[A-Za-z0-9]{1,}$");
    private static final Pattern PATTERN_NUMBER = Pattern.compile("^[0-9]*$");

    public static boolean isEmpty(String str) {
        if (str == null) {
            return true;
        }
        return str.trim().equals("");
    }

    public static boolean isNotEmpty(String str) {
        return (str == null || str.trim().equals("")) ? false : true;
    }

    public static boolean isLetterOrNumerOrUnderline(String str) {
        if (str == null) {
            return false;
        }
        return PATTERN_LETTER_NUMER_UNDERLINE.matcher(str).matches();
    }

    public static boolean isLetterOrNumber(String str) {
        if (str == null) {
            return false;
        }
        return PATTERN_LETTER_NUMER.matcher(str).matches();
    }

    public static boolean isNumber(String str) {
        if (str == null) {
            return false;
        }
        return PATTERN_NUMBER.matcher(str).matches();
    }

    public static boolean isBetween(String str, int i, int i2) {
        return !isEmpty(str) && str.trim().length() >= i && str.trim().length() <= i2;
    }

    public static boolean checkAccount(String str) {
        return isBetween(str, 6, 24) && isLetterOrNumber(str);
    }

    public static boolean checkPassword(String str) {
        return isBetween(str, 6, 12) && isLetterOrNumber(str);
    }

    public static boolean checkEmail(String str) {
        if (str == null || "".equals(str)) {
            return false;
        }
        return Pattern.compile("\\w+@(\\w+.)+[a-z]{2,3}").matcher(str).matches();
    }
}
