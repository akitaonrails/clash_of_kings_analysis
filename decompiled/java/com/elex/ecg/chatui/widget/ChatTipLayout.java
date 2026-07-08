package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.TextView;
import com.elex.ecg.chatui.lib.R;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class ChatTipLayout extends SkinCompatLinearLayout {
    private TextView mButtonView;
    private TextView mTitleView;

    public ChatTipLayout(Context context) {
        super(context);
    }

    public ChatTipLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public ChatTipLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_chat_fragment_tip_title);
        this.mButtonView = (TextView) findViewById(R.id.ecg_chatui_chat_fragment_tip_button);
    }

    public void setTitle(CharSequence charSequence) {
        TextView textView = this.mTitleView;
        if (textView != null) {
            textView.setText(charSequence);
        }
    }

    public void setButton(CharSequence charSequence, View.OnClickListener onClickListener) {
        TextView textView = this.mButtonView;
        if (textView != null) {
            textView.setText(charSequence);
            this.mButtonView.setOnClickListener(onClickListener);
        }
    }
}
