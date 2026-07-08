package com.parse;

import android.util.Log;

/* JADX INFO: loaded from: classes5.dex */
class PLog {
    public static final int LOG_LEVEL_NONE = Integer.MAX_VALUE;
    private static int logLevel = Integer.MAX_VALUE;

    PLog() {
    }

    public static void setLogLevel(int i) {
        logLevel = i;
    }

    public static int getLogLevel() {
        return logLevel;
    }

    private static void log(int i, String str, String str2, Throwable th) {
        int i2 = logLevel;
        if (i >= i2) {
            if (th == null) {
                Log.println(i2, str, str2);
                return;
            }
            Log.println(i2, str, str2 + '\n' + Log.getStackTraceString(th));
        }
    }

    static void v(String str, String str2, Throwable th) {
        log(2, str, str2, th);
    }

    static void v(String str, String str2) {
        v(str, str2, null);
    }

    static void d(String str, String str2, Throwable th) {
        log(3, str, str2, th);
    }

    static void d(String str, String str2) {
        d(str, str2, null);
    }

    static void i(String str, String str2, Throwable th) {
        log(4, str, str2, th);
    }

    static void i(String str, String str2) {
        i(str, str2, null);
    }

    static void w(String str, String str2, Throwable th) {
        log(5, str, str2, th);
    }

    static void w(String str, String str2) {
        w(str, str2, null);
    }

    static void e(String str, String str2, Throwable th) {
        log(6, str, str2, th);
    }

    static void e(String str, String str2) {
        e(str, str2, null);
    }
}
