package com.elex.chatservice.util;

import android.app.Activity;
import android.content.Context;
import android.media.AudioAttributes;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;

/* JADX INFO: loaded from: classes3.dex */
public class VibratorHelper {
    private static final String TAG = "VibratorHelper";

    public static void feedbackWithType() {
        feedbackWithType(0);
    }

    public static void feedbackWithType(int i) {
        if (!isEnable()) {
            Log.d(TAG, "Feedback disable");
            return;
        }
        Activity activity = ChatServiceController.hostActivity;
        if (activity == null || activity.isFinishing()) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "Video Play activity is nul or finish");
        } else {
            feedbackWithType(activity.getApplicationContext(), i);
        }
    }

    private static void feedbackWithType(Context context, int i) {
        try {
            Log.d(TAG, "Feedback type" + i);
            Vibrator vibrator = (Vibrator) context.getSystemService("vibrator");
            if (vibrator != null && vibrator.hasVibrator()) {
                long j = i == 1 ? 120L : 30L;
                if (Build.VERSION.SDK_INT >= 26) {
                    vibrator.vibrate(VibrationEffect.createOneShot(j, -1));
                    return;
                }
                AudioAttributes.Builder builder = new AudioAttributes.Builder();
                builder.setUsage(14);
                vibrator.vibrate(j, builder.build());
                return;
            }
            Log.d(TAG, "Feedback device not has vibrator");
        } catch (Exception unused) {
            Log.d(TAG, "Feedback type" + i);
        }
    }

    private static boolean isEnable() {
        return SwitchManager.isEnable(Constant.FEEDBACK);
    }
}
