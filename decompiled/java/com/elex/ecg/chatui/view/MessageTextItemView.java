package com.elex.ecg.chatui.view;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.helper.MessageClick;
import com.elex.ecg.chatui.helper.TextMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.MessageItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.TextMessageItem;

/* JADX INFO: loaded from: classes3.dex */
public class MessageTextItemView extends MessageItemView {
    private View mContentContainer;
    private TextView mContentView;
    private Handler mHandler;
    private ImageView mTranslateButton;
    private View mTranslateDivider;
    private TextView mTranslateTipView;
    private TextView mTranslateView;

    public MessageTextItemView(Context context) {
        super(context);
    }

    public MessageTextItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MessageTextItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_content_container);
        this.mContentView = (TextView) findViewById(R.id.ecg_chatui_chat_message_content);
        this.mTranslateDivider = findViewById(R.id.ecg_chatui_chat_message_translate_divider);
        this.mTranslateView = (TextView) findViewById(R.id.ecg_chatui_chat_message_translate_content);
        this.mTranslateTipView = (TextView) findViewById(R.id.ecg_chatui_chat_message_translate_tip);
        this.mTranslateButton = (ImageView) findViewById(R.id.ecg_chatui_chat_message_translate);
    }

    public View getContainer() {
        return this.mContentContainer;
    }

    public TextView getContentView() {
        return this.mContentView;
    }

    public void setContentTextColor(int i) {
        TextView textView = this.mContentView;
        if (textView != null) {
            textView.setTextColor(i);
        }
        TextView textView2 = this.mTranslateView;
        if (textView2 != null) {
            textView2.setTextColor(i);
        }
    }

    public ImageView getTranslateButton() {
        return this.mTranslateButton;
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        if (t == null || !(t instanceof TextMessageItem)) {
            return;
        }
        TextMessageItem textMessageItem = (TextMessageItem) t;
        TextMessageHelper.setText(this, textMessageItem);
        MessageItemView.MessageClickWrap messageClickWrap = new MessageItemView.MessageClickWrap(baseQuickAdapter, baseViewHolder, new MessageClick(baseQuickAdapter, baseViewHolder, this, textMessageItem.getMessage()));
        this.mContentContainer.setOnClickListener(messageClickWrap);
        this.mContentView.setOnClickListener(messageClickWrap);
    }

    public void setOriginText() {
        this.mContentView.setText(TextMessageHelper.getText(getContext(), this.mContentView, ((TextMessageItem) this.mMessageView).getMessage()));
        setTranslate(null, null);
    }

    public void setTranslateTextOnUIThread(final String str, final String str2) {
        runOnUIThread(new Runnable() { // from class: com.elex.ecg.chatui.view.MessageTextItemView.1
            @Override // java.lang.Runnable
            public void run() {
                MessageTextItemView.this.setTranslateText(str, str2);
            }
        });
    }

    public void setTranslateButtonVisibleOnUIThread(final boolean z) {
        runOnUIThread(new Runnable() { // from class: com.elex.ecg.chatui.view.MessageTextItemView.2
            @Override // java.lang.Runnable
            public void run() {
                MessageTextItemView.this.setTranslateButtonVisible(z);
            }
        });
    }

    public void setTranslateText(String str, String str2) {
        this.mContentView.setText(TextMessageHelper.getText(getContext(), this.mContentView, this.mMessageView.getMessage()));
        setTranslate(str, str2);
        setTranslateButtonVisible(false);
    }

    public void setTranslateButtonVisible(boolean z) {
        ImageView imageView = this.mTranslateButton;
        if (imageView != null) {
            imageView.setVisibility(z ? 0 : 8);
        }
    }

    private void setTranslate(String str, String str2) {
        View view = this.mTranslateDivider;
        if (view != null) {
            view.setVisibility(TextUtils.isEmpty(str) ? 8 : 0);
        }
        TextView textView = this.mTranslateView;
        if (textView != null) {
            textView.setText(str);
            this.mTranslateView.setVisibility(TextUtils.isEmpty(str) ? 8 : 0);
        }
        TextView textView2 = this.mTranslateTipView;
        if (textView2 != null) {
            textView2.setText(str2);
            this.mTranslateTipView.setVisibility(TextUtils.isEmpty(str2) ? 8 : 0);
        }
    }

    private void runOnUIThread(Runnable runnable) {
        if (runnable == null) {
            return;
        }
        if (this.mHandler == null) {
            this.mHandler = new Handler(Looper.getMainLooper());
        }
        this.mHandler.post(runnable);
    }
}
