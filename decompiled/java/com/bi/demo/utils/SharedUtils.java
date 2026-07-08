package com.bi.demo.utils;

import android.content.Context;
import android.content.SharedPreferences;

/* JADX INFO: loaded from: classes.dex */
public class SharedUtils {
    private static String APP_SAVE = "biConfig";
    public static SharedPreferences.Editor edit;
    public static SharedPreferences shared;

    public static void init(Context context) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(APP_SAVE, 4);
        shared = sharedPreferences;
        edit = sharedPreferences.edit();
    }

    private static SharedPreferences getSP(Context context) {
        if (shared == null) {
            shared = context.getSharedPreferences(APP_SAVE, 4);
        }
        return shared;
    }

    private static SharedPreferences.Editor getET(Context context) {
        SharedPreferences sharedPreferences = shared;
        if (sharedPreferences == null) {
            SharedPreferences sharedPreferences2 = context.getSharedPreferences(APP_SAVE, 4);
            shared = sharedPreferences2;
            edit = sharedPreferences2.edit();
        } else if (edit == null) {
            edit = sharedPreferences.edit();
        }
        return edit;
    }

    public static void setBoolean(Context context, String key, boolean value) {
        getET(context).putBoolean(key, value).commit();
    }

    public static void setString(Context context, String key, String value) {
        if (value == null || value.equals("")) {
            value = "";
        }
        getET(context).putString(key, value).commit();
    }

    public static void setInt(Context context, String key, int value) {
        getET(context).putInt(key, value).commit();
    }

    public static void setLong(Context context, String key, long value) {
        getET(context).putLong(key, value).commit();
    }

    public static String getString(Context context, String key) {
        return getSP(context).getString(key, null);
    }

    public static String getString(Context context, String key, String defVal) {
        return getSP(context).getString(key, defVal);
    }

    public static int getInt(Context context, String key) {
        return getSP(context).getInt(key, -1);
    }

    public static int getInt(Context context, String key, int defVal) {
        return getSP(context).getInt(key, defVal);
    }

    public static long getLong(Context context, String key) {
        return getSP(context).getLong(key, -1L);
    }

    public static long getLong(Context context, String key, long defVal) {
        return getSP(context).getLong(key, defVal);
    }

    public static boolean getBoolean(Context context, String key) {
        return getSP(context).getBoolean(key, false);
    }

    public static boolean getBoolean(Context context, String key, boolean defValue) {
        return getSP(context).getBoolean(key, defValue);
    }

    public static void remove(Context context, String key) {
        getET(context).remove(key).commit();
    }
}
