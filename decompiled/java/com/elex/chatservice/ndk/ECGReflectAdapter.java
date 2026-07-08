package com.elex.chatservice.ndk;

import android.app.Activity;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import java.lang.reflect.Method;

/* JADX INFO: loaded from: classes3.dex */
public class ECGReflectAdapter {
    private static final String TAG = "ECGReflectAdapter";

    public static void runOnGLThread(Runnable runnable) {
        try {
            Activity activity = ChatServiceController.hostActivity;
            if (activity != null && !activity.isFinishing()) {
                for (Method method : activity.getClass().getMethods()) {
                    if (method.getName().equals("runOnGLThread")) {
                        Log.d(TAG, "runOnGLThread");
                        method.invoke(activity, runnable);
                    }
                }
                return;
            }
            Log.d(TAG, "Game activity is null or finish!");
        } catch (Exception e) {
            Log.e(TAG, "runOnGLThread", e);
        }
    }
}
