package com.elex.ecg.chatui.utils;

import android.content.Context;
import android.util.Log;
import com.elex.ecg.chatui.manager.ChatManager;

/* JADX INFO: loaded from: classes3.dex */
public class ScaleUtil {
    private static final String TAG = "ScaleUtil";

    public static int dip2px(float f) {
        return (int) dip2pxF(f);
    }

    public static float dip2pxF(float f) {
        try {
            return (f * ChatManager.getContext().getResources().getDisplayMetrics().density) + 0.5f;
        } catch (Exception e) {
            Log.e(TAG, "dip2pxF", e);
            return f;
        }
    }

    public static double getScreenCorrectionFactor() {
        try {
            return ChatManager.getContext().getResources().getDisplayMetrics().densityDpi >= 480 ? 0.8d : 1.0d;
        } catch (Exception e) {
            Log.e(TAG, "getScreenCorrectionFactor", e);
            return 1.0d;
        }
    }

    public static int getStatusBarHeight(Context context) {
        try {
            int identifier = context.getResources().getIdentifier("status_bar_height", "dimen", "android");
            if (identifier > 0) {
                return context.getResources().getDimensionPixelSize(identifier);
            }
        } catch (Exception unused) {
        }
        return 0;
    }
}
