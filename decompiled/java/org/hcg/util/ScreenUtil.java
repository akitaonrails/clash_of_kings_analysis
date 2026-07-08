package org.hcg.util;

import android.app.Activity;
import android.content.Context;

/* JADX INFO: loaded from: classes7.dex */
public class ScreenUtil {
    public static int getNotchOrStatusBarHeight(Activity activity) {
        return Math.max(getNotchHeight(activity), getStatusBarHeight(activity));
    }

    public static int getNotchHeight(Activity activity) {
        return NotchUtils.getNotchHeight(activity);
    }

    public static int getStatusBarHeight(Context context) {
        int identifier = context.getResources().getIdentifier("status_bar_height", "dimen", "android");
        if (identifier > 0) {
            return context.getResources().getDimensionPixelSize(identifier);
        }
        return 0;
    }
}
