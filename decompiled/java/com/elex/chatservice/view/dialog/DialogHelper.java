package com.elex.chatservice.view.dialog;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.graphics.drawable.ColorDrawable;
import android.view.ContextThemeWrapper;
import android.view.Window;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.mamager.UIManager;

/* JADX INFO: loaded from: classes3.dex */
public class DialogHelper {
    private static Dialog sTipDialog;

    public static boolean checkActivity(Context context) {
        if (getActivity(context) != null) {
            return !r0.isDestroyed();
        }
        return false;
    }

    public static Activity getActivity(Context context) {
        if (context instanceof Activity) {
            return (Activity) context;
        }
        if (!(context instanceof ContextThemeWrapper)) {
            return null;
        }
        Context baseContext = ((ContextThemeWrapper) context).getBaseContext();
        if (baseContext instanceof Activity) {
            return (Activity) baseContext;
        }
        return null;
    }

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

    public static void showTipDialog(Context context, String str, long j) {
        if (checkActivity(context)) {
            hideTipDialog();
            Activity activity = (Activity) context;
            AlertDialog alertDialogCreate = new AlertDialog.Builder(activity).create();
            sTipDialog = alertDialogCreate;
            alertDialogCreate.setOwnerActivity(activity);
            sTipDialog.setCancelable(false);
            sTipDialog.show();
            Window window = sTipDialog.getWindow();
            window.setContentView(R.layout.cs__confirm_tip_dialog);
            window.setBackgroundDrawable(new ColorDrawable());
            window.setLayout(-1, -1);
            window.findViewById(R.id.exitBtn0_container).setVisibility(8);
            LinearLayout linearLayout = (LinearLayout) window.findViewById(R.id.exit_layout_container);
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) linearLayout.getLayoutParams();
            layoutParams.gravity = 17;
            layoutParams.topMargin = UIManager.dpToPx(25.0f);
            layoutParams.bottomMargin = UIManager.dpToPx(25.0f);
            linearLayout.setLayoutParams(layoutParams);
            TextView textView = (TextView) window.findViewById(R.id.alertTextView);
            textView.setGravity(17);
            textView.setText(str);
            UIManager.getMainHandler().postDelayed(new Runnable() { // from class: com.elex.chatservice.view.dialog.DialogHelper.1
                @Override // java.lang.Runnable
                public void run() {
                    DialogHelper.hideTipDialog();
                }
            }, j);
        }
    }

    public static void hideTipDialog() {
        try {
            Dialog dialog = sTipDialog;
            if (dialog != null) {
                dialog.dismiss();
                sTipDialog = null;
            }
        } catch (Exception unused) {
        }
    }
}
