package com.elex.chatservice.chatui.log;

/* JADX INFO: loaded from: classes.dex */
public class SDKLog {
    private static ILog sLog = new AndroidLog();

    public static void setLevel(int i) {
        sLog.setLevel(i);
    }

    public static int getLevel() {
        return sLog.getLevel();
    }

    public static void v(String str, String str2) {
        sLog.v(str, str2);
    }

    public static void v(String str, String str2, Throwable th) {
        sLog.v(str, str2, th);
    }

    public static void d(String str, String str2) {
        sLog.d(str, str2);
    }

    public static void d(String str, String str2, Throwable th) {
        sLog.d(str, str2, th);
    }

    public static void i(String str, String str2) {
        sLog.i(str, str2);
    }

    public static void i(String str, String str2, Throwable th) {
        sLog.i(str, str2, th);
    }

    public static void w(String str, String str2) {
        sLog.w(str, str2);
    }

    public static void w(String str, String str2, Throwable th) {
        sLog.w(str, str2, th);
    }

    public static void w(String str, Throwable th) {
        sLog.w(str, th);
    }

    public static void e(String str, String str2) {
        sLog.e(str, str2);
    }

    public static void e(String str, String str2, Throwable th) {
        sLog.e(str, str2, th);
    }

    public static void wtf(String str, String str2) {
        sLog.wtf(str, str2);
    }
}
