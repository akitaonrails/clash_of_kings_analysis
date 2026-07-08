package org.hcg.IF.permission;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.ColorDrawable;
import android.net.Uri;
import android.view.MotionEvent;
import android.view.View;
import android.view.Window;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import org.apache.commons.lang3.StringUtils;
import org.hcg.IF.IF;
import org.hcg.stac.empire.common.activity.CommonActivity;

/* JADX INFO: loaded from: classes7.dex */
public class PermissionHelper {
    static final float M_XY = 1.02f;
    static final float O_XY = 1.0f;

    public static void showPermissionDialog(final Activity activity, final String str, final String str2, final boolean z, final View.OnClickListener onClickListener, final boolean z2, final boolean z3) {
        activity.runOnUiThread(new Runnable() { // from class: org.hcg.IF.permission.PermissionHelper$$ExternalSyntheticLambda3
            @Override // java.lang.Runnable
            public final void run() {
                PermissionHelper.lambda$showPermissionDialog$2(activity, z3, z, str2, onClickListener, str, z2);
            }
        });
    }

    static /* synthetic */ void lambda$showPermissionDialog$2(final Activity activity, boolean z, final boolean z2, final String str, View.OnClickListener onClickListener, String str2, boolean z3) {
        View.OnClickListener onClickListener2;
        try {
            final AlertDialog alertDialogCreateAlertDialog = createAlertDialog(activity);
            if (alertDialogCreateAlertDialog == null) {
                return;
            }
            if (z) {
                onClickListener2 = new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionHelper$$ExternalSyntheticLambda1
                    @Override // android.view.View.OnClickListener
                    public final void onClick(View view) {
                        PermissionHelper.lambda$showPermissionDialog$0(activity, alertDialogCreateAlertDialog, view);
                    }
                };
            } else {
                onClickListener2 = new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionHelper$$ExternalSyntheticLambda2
                    @Override // android.view.View.OnClickListener
                    public final void onClick(View view) {
                        PermissionHelper.lambda$showPermissionDialog$1(z2, str, alertDialogCreateAlertDialog, view);
                    }
                };
            }
            View.OnClickListener onClickListener3 = onClickListener2;
            if (onClickListener == null) {
                setDialogView(alertDialogCreateAlertDialog, str2, 0, onClickListener3, z ? LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NOW) : "", false, null, "", true, true, true);
            } else if (z3) {
                setDialogView(alertDialogCreateAlertDialog, str2, 0, onClickListener3, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NOW), true, onClickListener, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NEXT_TIME), true, true, true);
            } else {
                setDialogView(alertDialogCreateAlertDialog, str2, 0, onClickListener3, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NOW), false, onClickListener, "", true, true, true);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    static /* synthetic */ void lambda$showPermissionDialog$0(Activity activity, AlertDialog alertDialog, View view) {
        IF r3 = (IF) activity;
        Intent intent = new Intent("android.settings.APPLICATION_DETAILS_SETTINGS");
        intent.setData(Uri.fromParts("package", r3.getPackageName(), null));
        r3.startActivityForResult(intent, CommonActivity.REQUEST_PERMISSION_MANUALLY);
        alertDialog.cancel();
    }

    static /* synthetic */ void lambda$showPermissionDialog$1(boolean z, String str, AlertDialog alertDialog, View view) {
        if (z) {
            PermissionSupervisor.getInstance().onInfoDialogConfirm(str);
        }
        alertDialog.cancel();
    }

    private static AlertDialog createAlertDialog(Context context) {
        try {
            return new AlertDialog.Builder(context).create();
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    private static Button setDialogView(final AlertDialog alertDialog, String str, int i, View.OnClickListener onClickListener, String str2, boolean z, final View.OnClickListener onClickListener2, String str3, boolean z2, boolean z3, boolean z4) {
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__confirm_dialog);
            if (!z4) {
                if (!z2) {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog);
                } else {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog, onClickListener);
                }
            }
            int i2 = 0;
            if (z3) {
                alertDialog.setCancelable(false);
            }
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            if (!z) {
                i2 = 8;
            }
            button2.setVisibility(i2);
            adjustConfirmDialog(textView, button, button2);
            textView.setText(str);
            if (StringUtils.isEmpty(str2)) {
                str2 = LanguageManager.getLangByKey("confirm");
            }
            button.setText(str2);
            button.setOnClickListener(onClickListener);
            if (StringUtils.isEmpty(str3)) {
                str3 = LanguageManager.getLangByKey("cancel_btn_label");
            }
            button2.setText(str3);
            button2.setOnClickListener(new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionHelper$$ExternalSyntheticLambda0
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    PermissionHelper.lambda$setDialogView$3(onClickListener2, alertDialog, view);
                }
            });
            return button;
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    static /* synthetic */ void lambda$setDialogView$3(View.OnClickListener onClickListener, AlertDialog alertDialog, View view) {
        if (onClickListener != null) {
            onClickListener.onClick(view);
        }
        alertDialog.cancel();
    }

    private static void setDismissListener(View view, final Dialog dialog) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: org.hcg.IF.permission.PermissionHelper.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void setDismissListener(View view, final Dialog dialog, final View.OnClickListener onClickListener) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: org.hcg.IF.permission.PermissionHelper.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                onClickListener.onClick(view2);
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void adjustConfirmDialog(TextView textView, Button button, Button button2) {
        setButtonEffect(button);
        setButtonEffect(button2);
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button2, ConfigManager.scaleRatio);
    }

    private static Window initAlertDialog(AlertDialog alertDialog, int i) {
        alertDialog.show();
        Window window = alertDialog.getWindow();
        window.setContentView(i);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        return window;
    }

    public static void setButtonEffect(Button button) {
        if (button == null) {
            return;
        }
        button.setOnTouchListener(new View.OnTouchListener() { // from class: org.hcg.IF.permission.PermissionHelper.3
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                int action = motionEvent.getAction();
                if (action == 0) {
                    view.setScaleX(PermissionHelper.M_XY);
                    view.setScaleY(PermissionHelper.M_XY);
                    return false;
                }
                if (action != 1 && action != 3 && action != 4) {
                    return false;
                }
                view.setScaleX(1.0f);
                view.setScaleY(1.0f);
                return false;
            }
        });
    }
}
