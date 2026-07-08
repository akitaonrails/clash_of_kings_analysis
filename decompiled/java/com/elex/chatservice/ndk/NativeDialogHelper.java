package com.elex.chatservice.ndk;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.graphics.drawable.ColorDrawable;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.view.Window;
import android.widget.Button;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageManager;

/* JADX INFO: loaded from: classes3.dex */
public class NativeDialogHelper {
    private static final String TAG = "NativeDialogHelper";

    public static void showDialog(final String str, final boolean z) {
        final Activity currentActivity;
        try {
            SDKLog.d(TAG, "notifNativeShowPrompt message: " + str + ", isNeedConfirm:" + z);
            if (!SwitchManager.isDisable(Constant.CHAT_NOTIFY_NATIVE_SHOW) && (currentActivity = ChatServiceController.getCurrentActivity()) != null && !currentActivity.isFinishing()) {
                if (Class.forName("com.elex.ecg.chatui.activity.ChatMainActivity").isInstance(currentActivity) || Class.forName("com.elex.ecg.chatui.activity.ChatActivity").isInstance(currentActivity)) {
                    currentActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.ndk.NativeDialogHelper.1
                        @Override // java.lang.Runnable
                        public void run() {
                            NativeDialogHelper.showDialogOnUIThread(currentActivity, str, z);
                        }
                    });
                }
            }
        } catch (Exception unused) {
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void showDialogOnUIThread(Activity activity, String str, boolean z) {
        try {
            if (activity.isFinishing()) {
                return;
            }
            final AlertDialog alertDialogCreate = new AlertDialog.Builder(activity).create();
            alertDialogCreate.setOwnerActivity(activity);
            alertDialogCreate.setCancelable(false);
            alertDialogCreate.show();
            Window window = alertDialogCreate.getWindow();
            window.setContentView(R.layout.cs__confirm_tip_dialog);
            window.setBackgroundDrawable(new ColorDrawable());
            window.setLayout(-1, -1);
            TextView textView = (TextView) window.findViewById(R.id.alertTextView);
            View viewFindViewById = window.findViewById(R.id.exitBtn0_container);
            Button button = (Button) window.findViewById(R.id.exitBtn0);
            textView.setText(str);
            button.setText(LanguageManager.getLangByKey("confirm"));
            if (z) {
                viewFindViewById.setVisibility(0);
                button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.ndk.NativeDialogHelper.2
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view) {
                        NativeDialogHelper.dialogDismissSafe(alertDialogCreate);
                    }
                });
            } else {
                viewFindViewById.setVisibility(8);
                new Handler(Looper.myLooper()).postDelayed(new Runnable() { // from class: com.elex.chatservice.ndk.NativeDialogHelper.3
                    @Override // java.lang.Runnable
                    public void run() {
                        NativeDialogHelper.dialogDismissSafe(alertDialogCreate);
                    }
                }, 2000L);
            }
        } catch (Exception unused) {
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void dialogDismissSafe(Dialog dialog) {
        if (dialog == null) {
            return;
        }
        try {
            Activity ownerActivity = dialog.getOwnerActivity();
            if (ownerActivity == null || ownerActivity.isDestroyed()) {
                return;
            }
            dialog.dismiss();
        } catch (Exception unused) {
        }
    }
}
