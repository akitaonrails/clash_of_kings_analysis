package com.ksyun.ks3.auth;

/* JADX INFO: loaded from: classes5.dex */
public class ValidateUtil {
    public static final int MAX_BUCKET_NAME_LENGTH = 63;
    public static final int MIN_BUCKET_NAME_LENGTH = 3;

    public static String validateBucketName(String str) {
        if (str != null && str.length() >= 3 && str.length() <= 63) {
            int i = 0;
            char c = 0;
            while (i < str.length()) {
                char cCharAt = str.charAt(i);
                if ((cCharAt < 'A' || cCharAt > 'Z') && cCharAt != ' ' && cCharAt != '\t' && cCharAt != '\r' && cCharAt != '\n') {
                    if (cCharAt == '.') {
                        if (c == '.' || c == '-') {
                            return null;
                        }
                    } else if (cCharAt == '-') {
                        if (c == '.') {
                            return null;
                        }
                    } else if (cCharAt < '0' || ((cCharAt > '9' && cCharAt < 'a') || cCharAt > 'z')) {
                    }
                    i++;
                    c = cCharAt;
                }
            }
            if (c == '.' || c == '-') {
                return null;
            }
            return str;
        }
        return null;
    }
}
