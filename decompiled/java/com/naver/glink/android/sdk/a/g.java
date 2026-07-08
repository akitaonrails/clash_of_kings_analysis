package com.naver.glink.android.sdk.a;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Point;
import android.text.TextUtils;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/* JADX INFO: compiled from: PrefUtils.java */
/* JADX INFO: loaded from: classes5.dex */
public class g {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f100a = "pref_channel_code";
    private static final String b = "pref_query_histories";
    private static final String c = "pref_game_user_id";
    private static final String d = "pref_game_user_filed_name";
    private static final String e = "pref_synced_game_user_id";
    private static final String f = "pref_transparentable";
    private static final String g = "pref_widget_show";
    private static final String h = "pref_widget_position_x";
    private static final String i = "pref_widget_position_y";
    private static final String j = "pref_use_record";
    private static final String k = "pref_use_close";
    private static final int l = 20;

    public static void a(Context context, String str) {
        if (context == null) {
            return;
        }
        j(context).edit().putString(f100a, str).apply();
    }

    public static String a(Context context) {
        if (context == null) {
            return null;
        }
        return j(context).getString(f100a, null);
    }

    private static SharedPreferences j(Context context) {
        return context.getSharedPreferences("cafeSdk", 0);
    }

    public static List<String> b(Context context) {
        return m.b((List<String>) Arrays.asList(TextUtils.split(j(context).getString(b, ""), ",")));
    }

    public static void b(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        List arrayList = new ArrayList(b(context));
        arrayList.remove(str);
        arrayList.add(0, str);
        if (arrayList.size() > 20) {
            arrayList = arrayList.subList(0, 19);
        }
        j(context).edit().putString(b, TextUtils.join(",", m.a((List<String>) arrayList))).apply();
    }

    public static void c(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        ArrayList arrayList = new ArrayList(b(context));
        arrayList.remove(str);
        j(context).edit().putString(b, TextUtils.join(",", m.a(arrayList))).apply();
    }

    public static void a(Context context, a aVar) {
        j(context).edit().putString(c, aVar == null ? null : aVar.f101a).putString(d, aVar != null ? aVar.b : null).apply();
    }

    public static a c(Context context) {
        String string = j(context).getString(c, "");
        String string2 = j(context).getString(d, "");
        if (TextUtils.isEmpty(string2)) {
            string2 = "게임 ID";
        }
        return new a(string, string2);
    }

    public static void d(Context context, String str) {
        if (context == null) {
            return;
        }
        j(context).edit().putString(e, str).apply();
    }

    public static String d(Context context) {
        if (context == null) {
            return null;
        }
        return j(context).getString(e, null);
    }

    public static void a(Context context, boolean z) {
        j(context).edit().putBoolean(f, z).apply();
    }

    public static boolean e(Context context) {
        return j(context).getBoolean(f, true);
    }

    public static void b(Context context, boolean z) {
        j(context).edit().putBoolean(g, z).apply();
    }

    public static boolean f(Context context) {
        return j(context).getBoolean(g, true);
    }

    public static void c(Context context, boolean z) {
        j(context).edit().putBoolean(j, z).apply();
    }

    public static boolean g(Context context) {
        return j(context).getBoolean(j, false);
    }

    public static void d(Context context, boolean z) {
        j(context).edit().putBoolean(k, z).apply();
    }

    public static boolean h(Context context) {
        return j(context).getBoolean(k, false);
    }

    public static void a(Context context, int i2, int i3) {
        j(context).edit().putInt(h, i2).putInt(i, i3).apply();
    }

    public static Point i(Context context) {
        Point point = new Point();
        point.x = j(context).getInt(h, -1);
        point.y = j(context).getInt(i, -1);
        return point;
    }

    /* JADX INFO: compiled from: PrefUtils.java */
    public static class a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final String f101a;
        public final String b;

        public a(String str, String str2) {
            this.f101a = str;
            this.b = str2;
        }

        public boolean a(Context context) {
            return TextUtils.isEmpty(this.f101a) || TextUtils.equals(this.f101a, g.d(context));
        }
    }
}
