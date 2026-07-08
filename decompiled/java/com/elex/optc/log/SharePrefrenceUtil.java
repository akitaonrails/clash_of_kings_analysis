package com.elex.optc.log;

import android.content.Context;

/* JADX INFO: loaded from: classes3.dex */
public class SharePrefrenceUtil {
    public static void remove(Context context, String str) {
        context.getSharedPreferences("optlog", 0).edit().remove(str).apply();
    }

    public static void putString(Context context, String str, String str2) {
        context.getSharedPreferences("optlog", 0).edit().putString(str, str2).apply();
    }

    public static String getString(Context context, String str, String str2) {
        return context.getSharedPreferences("optlog", 0).getString(str, str2);
    }

    public static void putInt(Context context, String str, int i) {
        context.getSharedPreferences("optlog", 0).edit().putInt(str, i).apply();
    }

    public static int getInt(Context context, String str, int i) {
        return context.getSharedPreferences("optlog", 0).getInt(str, i);
    }
}
