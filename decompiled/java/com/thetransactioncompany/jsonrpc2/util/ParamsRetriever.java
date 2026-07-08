package com.thetransactioncompany.jsonrpc2.util;

/* JADX INFO: loaded from: classes3.dex */
public abstract class ParamsRetriever {
    public abstract int size();

    protected static String getEnumStringMatch(String str, String[] strArr, boolean z) {
        for (String str2 : strArr) {
            if (z) {
                if (str2.equalsIgnoreCase(str)) {
                    return str2;
                }
            } else if (str2.equals(str)) {
                return str2;
            }
        }
        return null;
    }

    protected static <T extends Enum<T>> T getEnumStringMatch(String str, Class<T> cls, boolean z) {
        for (T t : cls.getEnumConstants()) {
            if (z) {
                if (t.toString().equalsIgnoreCase(str)) {
                    return t;
                }
            } else if (t.toString().equals(str)) {
                return t;
            }
        }
        return null;
    }
}
