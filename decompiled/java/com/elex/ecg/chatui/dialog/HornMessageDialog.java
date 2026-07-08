package com.elex.ecg.chatui.dialog;

import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.TextView;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.lib.R;

/* JADX INFO: loaded from: classes3.dex */
public class HornMessageDialog extends Dialog {
    private static final String TAG = "HornMessageDialog";
    private TextView mCancelView;
    private View mGoldLayout;
    private TextView mGoldView;
    private View mOkLayout;
    private TextView mOkView;
    private View mRootView;
    private TextView mTitleView;

    public HornMessageDialog(Context context) {
        super(context);
    }

    public HornMessageDialog(Context context, int i) {
        super(context, i);
    }

    protected HornMessageDialog(Context context, boolean z, DialogInterface.OnCancelListener onCancelListener) {
        super(context, z, onCancelListener);
    }

    @Override // android.app.Dialog
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        initView();
    }

    private void initView() {
        View viewInflate = View.inflate(getContext(), R.layout.ecg_chatui_dialog_chat_message_horn, null);
        this.mRootView = viewInflate;
        this.mTitleView = (TextView) viewInflate.findViewById(R.id.horn_message_title);
        this.mOkLayout = this.mRootView.findViewById(R.id.horn_message_ok_layout);
        this.mOkView = (TextView) this.mRootView.findViewById(R.id.horn_message_ok);
        this.mGoldLayout = this.mRootView.findViewById(R.id.horn_message_gold_layout);
        this.mGoldView = (TextView) this.mRootView.findViewById(R.id.horn_message_gold_count);
        this.mCancelView = (TextView) this.mRootView.findViewById(R.id.horn_message_cancel);
        setContentView(this.mRootView);
    }

    public void showHornMessageDialog(String str, boolean z, boolean z2, int i, View.OnClickListener onClickListener, View.OnClickListener onClickListener2) {
        if (DialogHelper.checkActivity(getContext())) {
            show();
            setHornMessage(str, z, z2, i, onClickListener, onClickListener2);
        }
    }

    private void setHornMessage(String str, boolean z, boolean z2, int i, final View.OnClickListener onClickListener, final View.OnClickListener onClickListener2) {
        this.mTitleView.setText(str);
        this.mOkView.setText(LanguageManager.getLangByKey("confirm"));
        this.mOkLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.dialog.HornMessageDialog.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                Log.d(HornMessageDialog.TAG, "onOk click");
                View.OnClickListener onClickListener3 = onClickListener;
                if (onClickListener3 != null) {
                    onClickListener3.onClick(view);
                }
                HornMessageDialog.this.dismiss();
            }
        });
        this.mCancelView.setVisibility(z ? 0 : 8);
        this.mCancelView.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        this.mCancelView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.dialog.HornMessageDialog.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                Log.d(HornMessageDialog.TAG, "onCancel click");
                View.OnClickListener onClickListener3 = onClickListener2;
                if (onClickListener3 != null) {
                    onClickListener3.onClick(view);
                }
                HornMessageDialog.this.dismiss();
            }
        });
        setOnCancelListener(new DialogInterface.OnCancelListener() { // from class: com.elex.ecg.chatui.dialog.HornMessageDialog.3
            @Override // android.content.DialogInterface.OnCancelListener
            public void onCancel(DialogInterface dialogInterface) {
                Log.d(HornMessageDialog.TAG, "onCancel");
                View.OnClickListener onClickListener3 = onClickListener2;
                if (onClickListener3 != null) {
                    onClickListener3.onClick(HornMessageDialog.this.mRootView);
                }
                HornMessageDialog.this.dismiss();
            }
        });
        this.mGoldLayout.setVisibility(z2 ? 0 : 8);
        this.mGoldView.setText(i + "");
    }
}
