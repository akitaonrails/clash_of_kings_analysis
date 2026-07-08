package com.naver.glink.android.sdk.a;

import android.content.ComponentName;
import android.content.Context;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageManager;
import android.util.Log;
import android.widget.Toast;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.login.neoid.NeoIdInAppBrowserActivity;
import com.naver.glink.android.sdk.ui.VideoPlayActivity;
import com.nhn.android.naverlogin.ui.OAuthLoginActivity;
import com.nhn.android.naverlogin.ui.OAuthLoginInAppBrowserActivity;
import java.util.Arrays;
import java.util.List;

/* JADX INFO: compiled from: Validate.java */
/* JADX INFO: loaded from: classes5.dex */
public class o {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f109a = "com.naver.glink.android.sdk.a.o";
    private static Boolean b;
    private static final String[][] c = {new String[]{"com.google.gson.Gson", "gson"}, new String[]{"com.bumptech.glide.Glide", "glide"}, new String[]{"com.android.volley.Network", "volly"}, new String[]{"com.squareup.otto.Bus", "otto"}, new String[]{"com.navercorp.volleyextensions.volleyer.Volleyer", "Naver volleyer"}, new String[]{"com.nhn.android.naverlogin.OAuthLogin", "Naver Id Login"}};
    private static final List<String> d = Arrays.asList("android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE", "android.permission.READ_EXTERNAL_STORAGE");

    public static boolean a(Context context) {
        if (context == null) {
            return false;
        }
        if (!Glink.isSupportAndroidVersion()) {
            Toast.makeText(context, context.getString(R.string.not_supported_os_version), 1).show();
            return false;
        }
        if (b == null) {
            try {
                a();
                b(context);
                c(context);
                b();
                b = true;
            } catch (Exception e) {
                b = false;
                Log.e(f109a, e.toString() + "\nusages guide links\n  > android: https://github.com/naver/cafe-sdk-android\n  > unity: https://github.com/naver/cafe-sdk-unity\n  > cocos2dx: https://github.com/naver/cafe-sdk-cocos2dx\n  > android: https://github.com/naver/cafe-sdk-unreal");
            }
        }
        return b.booleanValue();
    }

    private static void a() {
        int i = 0;
        while (true) {
            try {
                String[][] strArr = c;
                if (i >= strArr.length) {
                    return;
                }
                Class.forName(strArr[i][0]);
                i++;
            } catch (ClassNotFoundException unused) {
                String str = c[i][1];
                throw new IllegalStateException(String.format("library '%s' is not found. you must add library '%s' for use NAVER CAFE SDK", str, str));
            }
        }
    }

    private static void b(Context context) {
        for (String str : d) {
            if (!Glink.checkPermission(context, str)) {
                Log.e(f109a, str + " 권한이 없습니다.");
            }
        }
    }

    private static void c(Context context) {
        ActivityInfo activityInfo;
        List<Class> listAsList = Arrays.asList(OAuthLoginActivity.class, OAuthLoginInAppBrowserActivity.class, NeoIdInAppBrowserActivity.class, VideoPlayActivity.class);
        PackageManager packageManager = context.getPackageManager();
        for (Class cls : listAsList) {
            if (packageManager != null) {
                try {
                    activityInfo = packageManager.getActivityInfo(new ComponentName(context, (Class<?>) cls), 1);
                } catch (PackageManager.NameNotFoundException unused) {
                    activityInfo = null;
                }
            } else {
                activityInfo = null;
            }
            if (activityInfo == null) {
                throw new IllegalStateException(cls.getName() + " 설정이 없습니다.");
            }
        }
    }

    private static void b() {
        if (!com.naver.glink.android.sdk.c.d().d() && !com.naver.glink.android.sdk.c.d().e()) {
            throw new IllegalStateException("plug sdk 초기화를 해야 합니다.");
        }
    }
}
