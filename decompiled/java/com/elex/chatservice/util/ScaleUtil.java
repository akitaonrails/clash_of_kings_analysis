package com.elex.chatservice.util;

import android.content.Context;
import android.util.DisplayMetrics;
import android.util.TypedValue;
import android.view.WindowManager;
import android.widget.TextView;

/* JADX INFO: loaded from: classes3.dex */
public class ScaleUtil {
    private static int densityDpi = 0;
    private static boolean isPad = false;
    private static float scaleDensity;
    private static float screenDensity;
    private static int screenHeight;
    private static int screenWidth;
    private static int statusHeight;
    private static float xdpi;
    private static float ydpi;

    public static int getAdjustTextSize(float f, double d) {
        return (int) (((double) f) * d);
    }

    public static int getScreenDensity() {
        return densityDpi;
    }

    public static void initialize(Context context) {
        if (context == null || screenWidth > 0) {
            return;
        }
        DisplayMetrics displayMetrics = new DisplayMetrics();
        ((WindowManager) context.getSystemService("window")).getDefaultDisplay().getMetrics(displayMetrics);
        screenWidth = displayMetrics.widthPixels;
        screenHeight = displayMetrics.heightPixels;
        screenDensity = displayMetrics.density;
        scaleDensity = displayMetrics.scaledDensity;
        densityDpi = displayMetrics.densityDpi;
        xdpi = displayMetrics.xdpi;
        ydpi = displayMetrics.ydpi;
        if (Math.sqrt(Math.pow(screenWidth / xdpi, 2.0d) + Math.pow(screenHeight / ydpi, 2.0d)) >= 6.0d) {
            isPad = true;
        }
        try {
            Class<?> cls = Class.forName("com.android.internal.R$dimen");
            statusHeight = context.getResources().getDimensionPixelSize(Integer.parseInt(cls.getField("status_bar_height").get(cls.newInstance()).toString()));
        } catch (Exception e) {
            e.printStackTrace();
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "screenDensity", Float.valueOf(screenDensity), "densityDpi", Integer.valueOf(densityDpi), "statusHeight", Integer.valueOf(statusHeight), "screenWidth", Integer.valueOf(screenWidth), "screenHeight", Integer.valueOf(screenHeight));
    }

    public static double getScreenCorrectionFactor() {
        return densityDpi == 480 ? 0.8d : 1.0d;
    }

    public static double getFontScreenCorrectionFactor() {
        return densityDpi >= 320 ? 0.8d : 1.0d;
    }

    public static int dip2px(float f) {
        return (int) ((f * screenDensity) + 0.5f);
    }

    public static int px2dip(float f) {
        return (int) ((f / screenDensity) + 0.5f);
    }

    public static int sp2px(float f) {
        return (int) ((f * scaleDensity) + 0.5f);
    }

    public static int px2sp(float f) {
        return (int) ((f / scaleDensity) + 0.5f);
    }

    public static int getScreenWidth() {
        return screenWidth;
    }

    public static int getStatusHeight() {
        return statusHeight;
    }

    public static int getScreenHeight() {
        return screenHeight;
    }

    public static void adjustTextSize(TextView textView, double d) {
        textView.setTextSize(0, (int) (((double) textView.getTextSize()) * d));
    }

    public static int dip2px(Context context, float f) {
        return (context == null || context.getResources() == null || context.getResources().getDisplayMetrics() == null) ? (int) f : (int) ((f * context.getResources().getDisplayMetrics().density) + 0.5f);
    }

    public static int sp2px(Context context, float f) {
        return (context == null || context.getResources() == null || context.getResources().getDisplayMetrics() == null) ? (int) f : (int) ((f * context.getResources().getDisplayMetrics().scaledDensity) + 0.5f);
    }

    public static int px2dip(Context context, float f) {
        return (context == null || context.getResources() == null || context.getResources().getDisplayMetrics() == null) ? (int) f : (int) ((f / context.getResources().getDisplayMetrics().density) + 0.5f);
    }

    public static float dipToPixels(Context context, float f) {
        return TypedValue.applyDimension(1, f, context.getResources().getDisplayMetrics());
    }

    public static boolean isPad() {
        return isPad;
    }
}
