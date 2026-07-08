package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.util.AttributeSet;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.TextMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.emoji.EmojiTextView;
import com.facebook.internal.security.CertificateUtil;

/* JADX INFO: loaded from: classes3.dex */
public class SystemNoticeView extends RelativeLayout {
    private EmojiTextView mTitleView;

    public SystemNoticeView(Context context) {
        super(context);
    }

    public SystemNoticeView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public SystemNoticeView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (EmojiTextView) findViewById(R.id.ecg_chatui_alliance_notice_title);
    }

    public void setTitle(IMessage iMessage) {
        if (this.mTitleView != null) {
            Spannable text = TextMessageHelper.getText(getContext(), this.mTitleView, iMessage);
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
            spannableStringBuilder.append((CharSequence) iMessage.getSender().getName());
            spannableStringBuilder.append((CharSequence) CertificateUtil.DELIMITER);
            spannableStringBuilder.append((CharSequence) text);
            this.mTitleView.setText(spannableStringBuilder, TextView.BufferType.NORMAL);
        }
    }
}
