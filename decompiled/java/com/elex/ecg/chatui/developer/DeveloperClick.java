package com.elex.ecg.chatui.developer;

import android.R;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.SystemClock;
import android.text.Editable;
import android.text.TextUtils;
import android.view.View;
import android.widget.EditText;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;

/* JADX INFO: loaded from: classes3.dex */
public class DeveloperClick implements View.OnClickListener {
    private static final int COUNTS = 7;
    private static final String DEVELOPER_PASSWORD = "abc123";
    private static final long DURATION = 1000;
    private static final String TAG = "DeveloperClick";
    private long[] mHits = new long[7];

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (SwitchManager.isEnable(Constant.CHAT_DEVELOPER_SWITCH_AD)) {
            continuousClick(view, 7, 1000L);
        }
    }

    private void continuousClick(View view, int i, long j) {
        long[] jArr = this.mHits;
        System.arraycopy(jArr, 1, jArr, 0, jArr.length - 1);
        long[] jArr2 = this.mHits;
        jArr2[jArr2.length - 1] = SystemClock.uptimeMillis();
        if (this.mHits[0] >= SystemClock.uptimeMillis() - j) {
            this.mHits = new long[i];
            showDeveloperActivity(view.getContext());
        }
    }

    private void showDeveloperActivity(Context context) {
        Activity activity;
        if (!(context instanceof Activity) || (activity = (Activity) context) == null || activity.isFinishing()) {
            return;
        }
        showDialog(activity);
    }

    private void showDialog(final Activity activity) {
        final EditText editText = new EditText(activity);
        editText.setInputType(128);
        AlertDialog alertDialogCreate = new AlertDialog.Builder(activity).setTitle("密码").setIcon(R.drawable.ic_dialog_info).setView(editText).setPositiveButton("确定", new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.developer.DeveloperClick.1
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                Editable text = editText.getText();
                if (!TextUtils.isEmpty(text) && DeveloperClick.DEVELOPER_PASSWORD.endsWith(text.toString())) {
                    DeveloperClick.this.showDeveloperActivity(activity);
                }
            }
        }).setNegativeButton("取消", (DialogInterface.OnClickListener) null).create();
        if (activity == null || activity.isFinishing()) {
            return;
        }
        alertDialogCreate.show();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showDeveloperActivity(Activity activity) {
        Intent intent = new Intent(activity, (Class<?>) DeveloperActivity.class);
        intent.setFlags(1073741824);
        activity.startActivity(intent);
    }
}
