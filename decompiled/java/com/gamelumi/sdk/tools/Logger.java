package com.gamelumi.sdk.tools;

import android.util.Log;

/* JADX INFO: loaded from: classes3.dex */
public class Logger {
    private static final String TAG = "GameSdk";
    private static boolean isDebug = true;

    public static boolean isDebug() {
        return isDebug;
    }

    public static void setMode(boolean z) {
        isDebug = z;
    }

    public static void i(String str) {
        if (isDebug) {
            Log.i(TAG, str);
        } else {
            Log.i(TAG, "debugData was close ");
        }
    }

    public static void i(String str, String str2) {
        if (isDebug) {
            Log.i(str, str2);
        } else {
            Log.i(str, "debugData was close ");
        }
    }

    public static void e(String str) {
        if (isDebug) {
            Log.e(TAG, " :" + str);
            return;
        }
        Log.e(TAG, "debugData was close ");
    }

    public static void e(String str, String str2) {
        if (isDebug) {
            Log.e(str, " :" + str2);
            return;
        }
        Log.e(str, "debugData was close ");
    }
}
