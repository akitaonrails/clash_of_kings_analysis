package com.gamelumi.sdk.base;

import android.app.Dialog;
import android.content.Context;
import android.text.TextUtils;
import android.widget.TextView;
import com.gamelumi.sdk.R;

/* JADX INFO: loaded from: classes3.dex */
class LoadingDialog extends Dialog {
    private TextView mTvLoadingMessage;

    LoadingDialog(Context context) {
        super(context, R.style.Game100d_TranslucentGreyDialog);
        init();
    }

    private void init() {
        setContentView(R.layout.game100d_dialog_loading);
        this.mTvLoadingMessage = (TextView) findViewById(R.id.gamesdk_tv_loading_message);
        setCancelable(false);
        setCanceledOnTouchOutside(false);
    }

    void setMessage(String str) {
        if (TextUtils.isEmpty(str)) {
            this.mTvLoadingMessage.setVisibility(8);
        } else {
            this.mTvLoadingMessage.setText(str);
        }
    }
}
