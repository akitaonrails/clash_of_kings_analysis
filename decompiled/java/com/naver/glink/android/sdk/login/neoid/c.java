package com.naver.glink.android.sdk.login.neoid;

import android.content.Context;
import android.content.SharedPreferences;

/* JADX INFO: compiled from: NeoIdPreferenceManager.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f165a = "ACCESS_TOKEN";
    public static final String b = "SNS_CODE";
    private static final String c = "NeoIdPreferenceData";

    public static String a(Context context) {
        SharedPreferences sharedPreferencesC = c(context);
        return sharedPreferencesC == null ? "" : sharedPreferencesC.getString(f165a, "");
    }

    public static void a(Context context, String str) {
        SharedPreferences sharedPreferencesC = c(context);
        if (sharedPreferencesC == null) {
            return;
        }
        sharedPreferencesC.edit().putString(f165a, str).apply();
    }

    public static String b(Context context) {
        SharedPreferences sharedPreferencesC = c(context);
        return sharedPreferencesC == null ? "" : sharedPreferencesC.getString(b, "");
    }

    public static void b(Context context, String str) {
        SharedPreferences sharedPreferencesC = c(context);
        if (sharedPreferencesC == null) {
            return;
        }
        sharedPreferencesC.edit().putString(b, str).apply();
    }

    private static SharedPreferences c(Context context) {
        if (context == null) {
            return null;
        }
        return context.getSharedPreferences(c, 0);
    }
}
