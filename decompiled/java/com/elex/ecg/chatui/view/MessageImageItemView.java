package com.elex.ecg.chatui.view;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.helper.ImageMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IMessageView;

/* JADX INFO: loaded from: classes3.dex */
public class MessageImageItemView extends MessageItemView {
    private View mContentContainer;
    private ImageView mContentView;

    public MessageImageItemView(Context context) {
        super(context);
    }

    public MessageImageItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MessageImageItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_content_container);
        this.mContentView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_content);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        ImageMessageHelper.setImageMessage(this.mContentView, t);
    }
}
