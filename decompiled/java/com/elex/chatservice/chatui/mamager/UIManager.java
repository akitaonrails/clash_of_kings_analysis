package com.elex.chatservice.chatui.mamager;

import android.app.Activity;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.DisplayMetrics;
import android.view.WindowManager;
import com.elex.chatservice.chatui.log.SDKLog;

/* JADX INFO: loaded from: classes.dex */
public class UIManager {
    private static final String TAG = "UIManager";
    private static Context sContext;
    private static Activity sGameActivity;
    private static Handler sMainHandler = new Handler(Looper.getMainLooper());
    private static float sScreenDensity;
    private static int sScreenHeight;
    private static int sScreenWidth;

    public static void init(Activity activity) {
        sGameActivity = activity;
        sContext = activity.getApplicationContext();
        initScreenConfig();
    }

    private static void initScreenConfig() {
        DisplayMetrics displayMetrics = new DisplayMetrics();
        ((WindowManager) sContext.getSystemService("window")).getDefaultDisplay().getMetrics(displayMetrics);
        sScreenWidth = displayMetrics.widthPixels;
        sScreenHeight = displayMetrics.heightPixels;
        sScreenDensity = displayMetrics.density;
        SDKLog.d(TAG, "screenWidth:" + sScreenWidth + ", screenHeight:" + sScreenHeight + ", screenDensity" + sScreenDensity);
    }

    public static Context getContext() {
        return sContext;
    }

    public static Activity getGameActivity() {
        return sGameActivity;
    }

    public static int getScreenWidth() {
        return sScreenWidth;
    }

    public static int getScreenHeight() {
        return sScreenHeight;
    }

    public static float getScreenDensity() {
        return sScreenDensity;
    }

    public static Handler getMainHandler() {
        return sMainHandler;
    }

    public static int spToPx(float f) {
        return (int) ((f * sScreenDensity) + 0.5f);
    }

    public static int dpToPx(float f) {
        return (int) ((f * sScreenDensity) + 0.5f);
    }

    public static int pxToDp(float f) {
        return (int) ((f / sScreenDensity) + 0.5f);
    }

    public static boolean checkActivity(Activity activity) {
        return (activity == null || activity.isFinishing()) ? false : true;
    }

    public static String getString(Context context, String str) {
        return context.getString(getStringId(str));
    }

    public static int getDrawableId(String str) {
        return getId(sContext, "drawable", str);
    }

    public static int getColorId(String str) {
        return getId(sContext, "color", str);
    }

    public static int getStringId(String str) {
        return getId(sContext, "drawable", str);
    }

    public static int getId(Context context, String str, String str2) {
        try {
            if (TextUtils.isEmpty(str2)) {
                return 0;
            }
            return context.getResources().getIdentifier(str2, str, context.getPackageName());
        } catch (Exception unused) {
            return 0;
        }
    }
}
