package com.elex.optc.log.http.utils;

/* JADX INFO: loaded from: classes3.dex */
public class Exceptions {
    public static void illegalArgument(String str, Object... objArr) {
        throw new IllegalArgumentException(String.format(str, objArr));
    }
}
