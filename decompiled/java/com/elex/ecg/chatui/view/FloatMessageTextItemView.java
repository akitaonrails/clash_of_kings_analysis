package com.elex.ecg.chatui.view;

import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.text.Spannable;
import android.text.SpannableString;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.ImageSpan;
import android.util.AttributeSet;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.translate.Translate;
import com.elex.chatservice.translate.TranslateEntry;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.translate.TranslateResult;
import com.elex.ecg.chatui.helper.MessageFloatClick;
import com.elex.ecg.chatui.helper.TextMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.TextMessageItem;

/* JADX INFO: loaded from: classes3.dex */
public class FloatMessageTextItemView extends LinearLayout {
    private static final String TAG = "FloatMessageTextItemView";
    protected boolean mClickHandled;
    private TextView mContentView;
    protected IMessageView mMessageView;

    public FloatMessageTextItemView(Context context) {
        super(context);
    }

    public FloatMessageTextItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public FloatMessageTextItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        this.mContentView = (TextView) findViewById(R.id.ecg_chatui_chat_float_message_content);
    }

    public <T extends IMessageView> void setMessage(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        if (t == null) {
            return;
        }
        this.mMessageView = t;
        setMessageContent();
        setMessageClick(baseQuickAdapter, baseViewHolder);
    }

    private void setMessageContent() {
        IMessageView iMessageView = this.mMessageView;
        if (iMessageView instanceof TextMessageItem) {
            TextMessageItem textMessageItem = (TextMessageItem) iMessageView;
            this.mContentView.setMovementMethod(LinkMovementMethod.getInstance());
            if (textMessageItem.getMessage().getMessage() instanceof MsgItem) {
                if (TranslateHelper.hasTranslated((MsgItem) textMessageItem.getMessage().getMessage())) {
                    setTranslateMessageContent();
                } else {
                    setOriginalMessageContent();
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setOriginalMessageContent() {
        IMessageView iMessageView = this.mMessageView;
        if (iMessageView instanceof TextMessageItem) {
            TextMessageItem textMessageItem = (TextMessageItem) iMessageView;
            if (textMessageItem.getMessage().getMessage() instanceof MsgItem) {
                MsgItem msgItem = (MsgItem) textMessageItem.getMessage().getMessage();
                msgItem.hasTranslated = false;
                msgItem.isTranslatedByForce = false;
                msgItem.isOriginalLangByForce = true;
                this.mContentView.setText(getContentSpan(textMessageItem, msgItem, TextMessageHelper.getText(getContext(), this.mContentView, textMessageItem.getMessage())));
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setTranslateMessageContent() {
        IMessageView iMessageView = this.mMessageView;
        if (iMessageView instanceof TextMessageItem) {
            TextMessageItem textMessageItem = (TextMessageItem) iMessageView;
            if (textMessageItem.getMessage().getMessage() instanceof MsgItem) {
                MsgItem msgItem = (MsgItem) textMessageItem.getMessage().getMessage();
                this.mContentView.setText(getContentSpan(textMessageItem, msgItem, new SpannableString(msgItem.translateMsg)));
            }
        }
    }

    private void setMessageClick(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder) {
        IMessageView iMessageView = this.mMessageView;
        if (iMessageView instanceof TextMessageItem) {
            this.mContentView.setOnClickListener(new MessageClickWrap(baseQuickAdapter, baseViewHolder, new MessageFloatClick(baseQuickAdapter, baseViewHolder, this, ((TextMessageItem) iMessageView).getMessage())));
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setTranslateTextOnUIThread() {
        TextView textView = this.mContentView;
        if (textView != null) {
            textView.post(new Runnable() { // from class: com.elex.ecg.chatui.view.FloatMessageTextItemView.1
                @Override // java.lang.Runnable
                public void run() {
                    FloatMessageTextItemView.this.setTranslateMessageContent();
                }
            });
        }
    }

    private SpannableStringBuilder getContentSpan(TextMessageItem textMessageItem, MsgItem msgItem, Spannable spannable) {
        Drawable knightIcon;
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (SwitchManager.isEnable(Constant.CHAT_KNIGHT_ICON_SHOW) && SwitchManager.isEnable(Constant.CHAT_KNIGHT_ICON_SHOW_GAME) && (knightIcon = textMessageItem.getKnightIcon()) != null) {
            double lineHeight = ((double) this.mContentView.getLineHeight()) / ((double) knightIcon.getIntrinsicHeight());
            knightIcon.setBounds(0, 0, (int) (((double) knightIcon.getIntrinsicWidth()) * lineHeight), (int) (((double) knightIcon.getIntrinsicHeight()) * lineHeight));
            ImageSpan imageSpan = new ImageSpan(knightIcon, 1);
            spannableStringBuilder.insert(0, (CharSequence) "1");
            spannableStringBuilder.setSpan(imageSpan, 0, 1, 33);
        }
        if (textMessageItem != null && textMessageItem.getMessage() != null && textMessageItem.getMessage().getSender() != null) {
            String name = textMessageItem.getMessage().getSender().getName(true);
            if (!TextUtils.isEmpty(name)) {
                int length = spannableStringBuilder.length();
                spannableStringBuilder.append((CharSequence) name).append((CharSequence) ": ");
                spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.parseColor("#DEDEDE")), length, name.length() + 2, 33);
            }
        }
        if (!TextUtils.isEmpty(spannable)) {
            int length2 = spannableStringBuilder.length();
            spannableStringBuilder.append((CharSequence) spannable);
            spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.parseColor("#B8AC84")), length2, spannable.length() + length2, 33);
        }
        appendTranslate(spannableStringBuilder, msgItem);
        return spannableStringBuilder;
    }

    private void appendTranslate(SpannableStringBuilder spannableStringBuilder, MsgItem msgItem) {
        if (msgItem != null) {
            try {
                if (isTranslateButtonVisible(msgItem)) {
                    spannableStringBuilder.append("  ");
                    Drawable drawable = getContext().getResources().getDrawable(com.elex.chatservice.R.drawable.translate_animation_btn);
                    double lineHeight = ((double) this.mContentView.getLineHeight()) / ((double) drawable.getIntrinsicHeight());
                    drawable.setBounds(0, 0, (int) (((double) drawable.getIntrinsicWidth()) * lineHeight), (int) (((double) drawable.getIntrinsicHeight()) * lineHeight));
                    int length = spannableStringBuilder.length();
                    int i = length - 1;
                    if (i < 0) {
                        return;
                    }
                    spannableStringBuilder.setSpan(new ImageSpan(drawable), i, length, 33);
                    spannableStringBuilder.setSpan(new TranslateClickSpan(msgItem), i, length, 33);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "appendTranslate err:", e);
            }
        }
    }

    private boolean isTranslateButtonVisible(MsgItem msgItem) {
        return (msgItem == null || msgItem.isSelfMsg() || msgItem.isTipMsg() || !TranslateHelper.isTranslateEnable(msgItem) || SwitchManager.isDisable(Constant.CHAT_TRANSLATE) || msgItem.isOriginalSameAsTargetLang()) ? false : true;
    }

    private class TranslateClickSpan extends ClickableSpan {
        private MsgItem msgItem;

        public TranslateClickSpan(MsgItem msgItem) {
            this.msgItem = msgItem;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            SDKLog.d(FloatMessageTextItemView.TAG, "onClick");
            FloatMessageTextItemView.this.mClickHandled = true;
            MsgItem msgItem = this.msgItem;
            if (msgItem == null || msgItem.canNotShowTranslateQuickActionMenu()) {
                return;
            }
            if (this.msgItem.canShowTranslateMsg() || (this.msgItem.isTranslatedByForce && !this.msgItem.isOriginalLangByForce)) {
                FloatMessageTextItemView.this.setOriginalMessageContent();
                return;
            }
            if (this.msgItem.isTranslateMsgValid()) {
                this.msgItem.hasTranslated = true;
                this.msgItem.isTranslatedByForce = true;
                this.msgItem.hasTranslatedByForce = true;
                this.msgItem.isOriginalLangByForce = false;
                FloatMessageTextItemView.this.setTranslateMessageContent();
                return;
            }
            this.msgItem.isTranslating = true;
            TranslateHelper.translate(this.msgItem, new Translate.Listener() { // from class: com.elex.ecg.chatui.view.FloatMessageTextItemView.TranslateClickSpan.1
                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                    TranslateClickSpan.this.msgItem.isTranslating = false;
                    TranslateClickSpan.this.msgItem.isOriginalLangByForce = false;
                    FloatMessageTextItemView.this.setTranslateTextOnUIThread();
                }

                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateError(TranslateEntry translateEntry) {
                    TranslateClickSpan.this.msgItem.isTranslating = false;
                }
            });
        }
    }

    protected class MessageClickWrap implements View.OnClickListener {
        final BaseQuickAdapter adapter;
        final BaseViewHolder holder;
        final View.OnClickListener listener;

        MessageClickWrap(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, View.OnClickListener onClickListener) {
            this.adapter = baseQuickAdapter;
            this.holder = baseViewHolder;
            this.listener = onClickListener;
        }

        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            if (FloatMessageTextItemView.this.mClickHandled) {
                FloatMessageTextItemView.this.mClickHandled = false;
                return;
            }
            View.OnClickListener onClickListener = this.listener;
            if (onClickListener != null) {
                onClickListener.onClick(view);
            }
        }
    }
}
