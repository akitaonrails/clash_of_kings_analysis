package org.hcg.stac.empire.core.util;

import android.util.Log;

/* JADX INFO: loaded from: classes7.dex */
public final class DebugLog {
    public static final String GAME_TAG = "COK";
    private static int logLevel = 6;

    private DebugLog() {
    }

    public static void setLogLevel(int i) {
        logLevel = i;
    }

    public static int d(String str) {
        return d(GAME_TAG, str);
    }

    public static int d(String str, String str2) {
        if (logLevel <= 3) {
            return Log.d(str, str2);
        }
        return 0;
    }

    public static int d(String str, Throwable th) {
        return d(GAME_TAG, str, th);
    }

    public static int d(String str, String str2, Throwable th) {
        if (logLevel <= 3) {
            return Log.d(str, str2, th);
        }
        return 0;
    }

    public static int i(String str) {
        return i(GAME_TAG, str);
    }

    public static int i(String str, String str2) {
        if (logLevel <= 4) {
            return Log.i(str, str2);
        }
        return 0;
    }

    public static int i(String str, Throwable th) {
        if (logLevel <= 4) {
            return Log.i(GAME_TAG, str, th);
        }
        return 0;
    }

    public static int i(String str, String str2, Throwable th) {
        if (logLevel <= 4) {
            return Log.i(str, str2, th);
        }
        return 0;
    }

    public static int w(String str) {
        return w(GAME_TAG, str);
    }

    public static int w(String str, String str2) {
        if (logLevel <= 5) {
            return Log.w(str, str2);
        }
        return 0;
    }

    public static int w(String str, Throwable th) {
        return w(GAME_TAG, str, th);
    }

    public static int w(String str, String str2, Throwable th) {
        if (logLevel <= 5) {
            return Log.w(str, str2, th);
        }
        return 0;
    }

    public static int e(String str) {
        return e(GAME_TAG, str);
    }

    public static int e(String str, String str2) {
        if (logLevel <= 6) {
            return Log.e(str, str2);
        }
        return 0;
    }

    public static int e(String str, Throwable th) {
        return e(GAME_TAG, str, th);
    }

    public static int e(String str, String str2, Throwable th) {
        if (logLevel <= 6) {
            return Log.e(str, str2, th);
        }
        return 0;
    }
}
