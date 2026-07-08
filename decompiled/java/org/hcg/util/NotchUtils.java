package org.hcg.util;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.util.Log;
import android.view.DisplayCutout;
import android.view.WindowInsets;

/* JADX INFO: loaded from: classes7.dex */
public class NotchUtils {
    private static final String TAG = "NotchUtils";

    private static int getOppoNotchSize() {
        return 80;
    }

    public static int getNotchHeight(Activity activity) {
        int standardCutoutHeight = getStandardCutoutHeight(activity);
        if (standardCutoutHeight > 0) {
            return standardCutoutHeight;
        }
        if (isHuaweiNotch(activity)) {
            return getHuaweiNotchSize(activity);
        }
        if (isXiaomiNotch(activity)) {
            return getXiaomiNotchSize(activity);
        }
        if (isOppoNotch(activity)) {
            return getOppoNotchSize();
        }
        if (isVivoNotch(activity)) {
            return getVivoNotchSize(activity);
        }
        return 0;
    }

    private static int getStandardCutoutHeight(Activity activity) {
        WindowInsets rootWindowInsets;
        DisplayCutout displayCutout;
        if (Build.VERSION.SDK_INT < 28 || (rootWindowInsets = activity.getWindow().getDecorView().getRootWindowInsets()) == null || (displayCutout = rootWindowInsets.getDisplayCutout()) == null) {
            return 0;
        }
        return displayCutout.getSafeInsetTop();
    }

    private static boolean isHuaweiNotch(Context context) {
        try {
            Class<?> clsLoadClass = context.getClassLoader().loadClass("com.huawei.android.util.HwNotchSizeUtil");
            return ((Boolean) clsLoadClass.getMethod("hasNotchInScreen", null).invoke(clsLoadClass, null)).booleanValue();
        } catch (Exception e) {
            Log.e(TAG, "isHuaweiNotch: Exception", e);
            return false;
        }
    }

    private static int getHuaweiNotchSize(Context context) {
        try {
            Class<?> clsLoadClass = context.getClassLoader().loadClass("com.huawei.android.util.HwNotchSizeUtil");
            int[] iArr = (int[]) clsLoadClass.getMethod("getNotchSize", null).invoke(clsLoadClass, null);
            if (iArr == null || iArr.length <= 1) {
                return 0;
            }
            return iArr[1];
        } catch (Exception e) {
            Log.e(TAG, "getHuaweiNotchSize: Exception", e);
            return 0;
        }
    }

    private static boolean isXiaomiNotch(Context context) {
        try {
            return ((Boolean) Class.forName("android.os.SystemProperties").getMethod("getBoolean", String.class, Boolean.TYPE).invoke(null, "ro.miui.notch", false)).booleanValue();
        } catch (Exception e) {
            Log.e(TAG, "isXiaomiNotch: Exception", e);
            return false;
        }
    }

    private static int getXiaomiNotchSize(Context context) {
        int identifier = context.getResources().getIdentifier("notch_height", "dimen", "android");
        if (identifier > 0) {
            return context.getResources().getDimensionPixelSize(identifier);
        }
        return 0;
    }

    private static boolean isOppoNotch(Context context) {
        try {
            return context.getPackageManager().hasSystemFeature("com.oppo.feature.screen.heteromorphism");
        } catch (Exception e) {
            Log.e(TAG, "isOppoNotch: Exception", e);
            return false;
        }
    }

    private static boolean isVivoNotch(Context context) {
        try {
            return ((Boolean) Class.forName("android.util.FtFeature").getMethod("isFeatureSupport", Integer.TYPE).invoke(null, 32)).booleanValue();
        } catch (Exception e) {
            Log.e(TAG, "isVivoNotch: Exception", e);
            return false;
        }
    }

    private static int getVivoNotchSize(Context context) {
        int identifier = context.getResources().getIdentifier("status_bar_height", "dimen", "android");
        if (identifier > 0) {
            return context.getResources().getDimensionPixelSize(identifier);
        }
        return 0;
    }
}
