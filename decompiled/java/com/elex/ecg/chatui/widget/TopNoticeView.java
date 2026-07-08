package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.ecg.chatui.lib.R;

/* JADX INFO: loaded from: classes3.dex */
public class TopNoticeView extends RelativeLayout {
    private TextView mTitleView;

    public TopNoticeView(Context context) {
        super(context);
    }

    public TopNoticeView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public TopNoticeView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_top_notice_title);
    }

    public void setTitle(String str) {
        TextView textView = this.mTitleView;
        if (textView != null) {
            textView.setText(str);
        }
    }
}
