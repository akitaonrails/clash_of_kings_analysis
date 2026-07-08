package com.elex.chatservice.verify;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.graphics.drawable.ColorDrawable;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.Button;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;

/* JADX INFO: loaded from: classes3.dex */
public class VerifiedManager {
    private static final String TAG = "VerifiedManager";
    private static Dialog sVerifiedDialog;

    public static boolean checkVerified(Context context) {
        if (isVerified()) {
            return true;
        }
        showConfirmDialog(context);
        return false;
    }

    private static void showConfirmDialog(Context context) {
        if (context == null || !(context instanceof Activity)) {
            return;
        }
        Activity activity = (Activity) context;
        if (activity.isFinishing()) {
            return;
        }
        final AlertDialog alertDialogCreate = new AlertDialog.Builder(activity).create();
        alertDialogCreate.setCancelable(false);
        alertDialogCreate.show();
        Window window = alertDialogCreate.getWindow();
        window.setContentView(R.layout.cs__confirm_dialog);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        TextView textView = (TextView) window.findViewById(R.id.alertTextView);
        Button button = (Button) window.findViewById(R.id.exitBtn0);
        Button button2 = (Button) window.findViewById(R.id.exitBtn1);
        textView.setText("根据文化部《网络游戏管理暂行办法》规定，网络游戏用户需使用有效身份证进行实名认证。");
        button.setText("马上认证");
        button2.setText("稍后再说");
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.verify.VerifiedManager.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AlertDialog alertDialog = alertDialogCreate;
                if (alertDialog != null) {
                    alertDialog.dismiss();
                }
                VerifiedManager.gotoVerified();
            }
        });
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.verify.VerifiedManager.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AlertDialog alertDialog = alertDialogCreate;
                if (alertDialog != null) {
                    alertDialog.dismiss();
                }
            }
        });
    }

    public static void showVerifiedDialog(final boolean z) {
        Log.d(TAG, "showVerifiedDialog");
        final Activity activity = ChatServiceController.hostActivity;
        if (activity == null || activity.isFinishing()) {
            Log.d(TAG, "activity is null or finish");
        } else {
            activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.verify.VerifiedManager.3
                @Override // java.lang.Runnable
                public void run() {
                    VerifiedManager.showVerifiedDialogOnUI(activity, z);
                }
            });
        }
    }

    public static void closeVerifiedDialog() {
        Log.d(TAG, "closeVerifiedDialog");
        Activity activity = ChatServiceController.hostActivity;
        if (activity == null || activity.isFinishing()) {
            Log.d(TAG, "activity is null or finish");
        } else {
            activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.verify.VerifiedManager.4
                @Override // java.lang.Runnable
                public void run() {
                    VerifiedManager.closeVerifiedDialogOnUI();
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void closeVerifiedDialogOnUI() {
        Log.d(TAG, "closeVerifiedDialogOnUI");
        Dialog dialog = sVerifiedDialog;
        if (dialog == null || !dialog.isShowing()) {
            return;
        }
        sVerifiedDialog.dismiss();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void showVerifiedDialogOnUI(Activity activity, final boolean z) {
        Log.d(TAG, "showVerifiedDialogOnUI");
        if (activity == null || activity.isFinishing()) {
            Log.d(TAG, "activity is null or finish");
            return;
        }
        closeVerifiedDialogOnUI();
        Dialog dialog = new Dialog(activity);
        sVerifiedDialog = dialog;
        dialog.setCancelable(false);
        sVerifiedDialog.show();
        View viewInflate = LayoutInflater.from(activity).inflate(R.layout.cs_verified_dialog, (ViewGroup) null);
        sVerifiedDialog.getWindow().setContentView(viewInflate);
        sVerifiedDialog.getWindow().setBackgroundDrawable(new ColorDrawable());
        sVerifiedDialog.getWindow().setLayout(-1, -1);
        final VerifiedView verifiedView = (VerifiedView) viewInflate.findViewById(R.id.cs_verified_layout);
        verifiedView.setCancelable(z);
        if (z) {
            verifiedView.setCancelClick(new View.OnClickListener() { // from class: com.elex.chatservice.verify.VerifiedManager.5
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    VerifiedManager.closeVerifiedDialogOnUI();
                }
            });
        }
        verifiedView.setConfirmClick(new View.OnClickListener() { // from class: com.elex.chatservice.verify.VerifiedManager.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (z) {
                    VerifiedManager.closeVerifiedDialogOnUI();
                }
                VerifiedManager.authNameAndIdCard(verifiedView.getName(), verifiedView.getIdCard(), verifiedView.getType());
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void authNameAndIdCard(String str, String str2, int i) {
        if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            Log.d(TAG, "authNameAndIdCard name or icCard is null!");
        } else {
            ECGNativeJniAdapter.authNameAndIdCard(str, str2, i);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void gotoVerified() {
        if (ChatUIManager.enableChatUI()) {
            gotoVerifiedChatUI();
        } else {
            ChatServiceController.doHostAction("showRealNameAuthView", "", "", "", false);
        }
    }

    private static void gotoVerifiedChatUI() {
        try {
            Class.forName("com.elex.ecg.chatui.helper.GameAction").getMethod("showRealNameAuthView", null).invoke(null, null);
        } catch (Exception e) {
            Log.e(TAG, "gotoVerifiedChatUI", e);
        }
    }

    public static boolean isVerified() {
        if (!isVerifiedEnable()) {
            return true;
        }
        try {
            return ECGNativeJniAdapter.isRealNameAuth();
        } catch (Error e) {
            Log.d(TAG, e.getMessage());
            return false;
        } catch (Exception e2) {
            Log.d(TAG, e2.getMessage());
            return false;
        }
    }

    private static boolean isVerifiedEnable() {
        return SwitchManager.isDisable(Constant.NO_NEED_REALNAME_AUTH);
    }
}
