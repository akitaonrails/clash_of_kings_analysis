package com.navercorp.volleyextensions.volleyer.util;

import java.security.SecureRandom;

/* JADX INFO: loaded from: classes5.dex */
public class StringUtils {
    private static char[] chars;

    static {
        initDefaultChars();
    }

    private static void initDefaultChars() {
        char[] cArr = new char[62];
        chars = cArr;
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890".getChars(0, 62, cArr, 0);
    }

    public static String generateRandom(int i) {
        if (i < 0) {
            return null;
        }
        if (i == 0) {
            return "";
        }
        char[] cArr = new char[i];
        int length = chars.length;
        SecureRandom secureRandom = new SecureRandom();
        for (int i2 = 0; i2 < i; i2++) {
            cArr[i2] = chars[secureRandom.nextInt(length)];
        }
        return String.valueOf(cArr);
    }

    public static boolean isEmpty(String str) {
        return str == null || "".equals(str);
    }
}
