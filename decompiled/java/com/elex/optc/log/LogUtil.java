package com.elex.optc.log;

import android.util.Log;

/* JADX INFO: loaded from: classes3.dex */
public class LogUtil {
    public static void v(String str, String str2) {
        if (OPTCLogInstance.getInstance().debugEnable) {
            Log.v(str, str2 + "");
        }
    }

    public static void d(String str, String str2) {
        if (OPTCLogInstance.getInstance().debugEnable) {
            Log.d(str, str2 + "");
        }
    }

    public static void i(String str, String str2) {
        if (OPTCLogInstance.getInstance().debugEnable) {
            Log.i(str, str2 + "");
        }
    }

    public static void w(String str, String str2) {
        if (OPTCLogInstance.getInstance().debugEnable) {
            Log.w(str, str2 + "");
        }
    }

    public static void e(String str, String str2) {
        if (OPTCLogInstance.getInstance().debugEnable) {
            Log.e(str, str2 + "");
        }
    }
}
