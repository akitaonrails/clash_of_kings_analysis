package com.elex.ecg.chatui.view;

import android.app.Activity;
import android.content.Context;
import android.text.Spannable;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.util.AttributeSet;
import android.util.Log;
import android.view.View;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.ImageView;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.widget.AvatarView;
import com.elex.ecg.chatui.widget.NameView;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public abstract class MessageItemView extends SkinCompatLinearLayout {
    private static final String TAG = "MessageItemView";
    protected AvatarView mAvatarView;
    protected View mChoiceLayout;
    protected CheckBox mChoiceView;
    protected TextView mErrorTipView;
    protected IMessageView mMessageView;
    protected ImageView mSendFailView;
    protected ProgressBar mSendProgress;
    protected TextView mTimeTipView;
    protected NameView mTitleView;

    public abstract <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t);

    public MessageItemView(Context context) {
        super(context);
    }

    public MessageItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MessageItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initItemView();
    }

    private void initItemView() {
        this.mChoiceLayout = findViewById(R.id.ecg_chatui_chat_message_choice_layout);
        this.mChoiceView = (CheckBox) findViewById(R.id.ecg_chatui_chat_message_choice);
        this.mTimeTipView = (TextView) findViewById(R.id.ecg_chatui_chat_message_time_tip);
        this.mAvatarView = (AvatarView) findViewById(R.id.ecg_chatui_avater_container);
        this.mTitleView = (NameView) findViewById(R.id.ecg_chatui_chat_message_title);
        this.mErrorTipView = (TextView) findViewById(R.id.ecg_chatui_chat_message_error_tip);
        this.mSendFailView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_fail);
        this.mSendProgress = (ProgressBar) findViewById(R.id.ecg_chatui_chat_message_progressbar);
    }

    public <T extends IMessageView> void setMessage(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        if (t == null) {
            return;
        }
        this.mMessageView = t;
        setChoice(baseQuickAdapter, baseViewHolder);
        setTimeTip(t);
        setPlayer(baseQuickAdapter, baseViewHolder, t);
        setMessageContent(baseQuickAdapter, baseViewHolder, t);
        setSendState(t);
        setErrorTip(t);
    }

    protected <T extends IMessageView> void setChoice(final BaseQuickAdapter baseQuickAdapter, final BaseViewHolder baseViewHolder) {
        boolean zIsChoiceMode = ChatAdapter.isChoiceMode(baseQuickAdapter);
        View view = this.mChoiceLayout;
        boolean z = false;
        if (view != null) {
            if (zIsChoiceMode) {
                if (this.mMessageView.isNpc() || !this.mMessageView.isReceive()) {
                    this.mChoiceLayout.setVisibility(4);
                } else {
                    this.mChoiceLayout.setVisibility(0);
                }
            } else {
                view.setVisibility(8);
            }
        }
        if (zIsChoiceMode && ChatAdapter.isItemChecked(baseQuickAdapter, baseViewHolder)) {
            z = true;
        }
        CheckBox checkBox = this.mChoiceView;
        if (checkBox != null) {
            checkBox.setOnCheckedChangeListener(null);
            this.mChoiceView.setChecked(z);
            this.mChoiceView.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.view.MessageItemView.1
                @Override // android.widget.CompoundButton.OnCheckedChangeListener
                public void onCheckedChanged(CompoundButton compoundButton, boolean z2) {
                    ChatAdapter.setItemChecked(baseQuickAdapter, baseViewHolder);
                }
            });
        }
    }

    protected <T extends IMessageView> void setPlayer(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        MsgItem msgItem = (MsgItem) t.getMessage().getMessage();
        if (!SwitchManager.isEnable(Constant.CHAT_ANONYMOUS_RED_PACKAGE) && msgItem != null && msgItem.post == 12 && msgItem.isClicked && msgItem.uid != UserManager.getInstance().getCurrentUserId()) {
            this.mAvatarView.setAvatarResource(com.elex.chatservice.R.drawable.g032);
            this.mTitleView.setName(LanguageManager.getLangByKey(LanguageKeys.YOUR_ALLY), null, false);
        } else {
            t.setAvatar(this.mAvatarView);
            this.mAvatarView.setOnClickListener(new MessageClickWrap(baseQuickAdapter, baseViewHolder, new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.MessageItemView.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    MessageItemView.this.mMessageView.showPlayer();
                }
            }));
            this.mTitleView.setName(t.getName(), t.getVip(), t.isSVip(), t.getNationalFlag(), t.getKnightIcon());
        }
    }

    protected <T extends IMessageView> void setTimeTip(T t) {
        if (t.showTimeTip()) {
            this.mTimeTipView.setText(t.getTimeTip());
            this.mTimeTipView.setVisibility(0);
        } else {
            this.mTimeTipView.setVisibility(8);
        }
    }

    protected <T extends IMessageView> void setSendState(T t) {
        if (t.isReceive()) {
            ProgressBar progressBar = this.mSendProgress;
            if (progressBar != null) {
                progressBar.setVisibility(8);
            }
            ImageView imageView = this.mSendFailView;
            if (imageView != null) {
                imageView.setVisibility(8);
                return;
            }
            return;
        }
        int state = t.getState();
        this.mSendProgress.setVisibility(state == 0 ? 0 : 8);
        this.mSendFailView.setVisibility(1 == state ? 0 : 8);
        if (SwitchManager.isEnable(Constant.ECG_CHAT_SHOW_CHAT_OPT_LIMIT) && 1 == state) {
            this.mSendFailView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.MessageItemView$$ExternalSyntheticLambda0
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    this.f$0.m362lambda$setSendState$0$comelexecgchatuiviewMessageItemView(view);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$setSendState$0$com-elex-ecg-chatui-view-MessageItemView, reason: not valid java name */
    /* synthetic */ void m362lambda$setSendState$0$comelexecgchatuiviewMessageItemView(View view) {
        IMessageView iMessageView = this.mMessageView;
        String str = "";
        String errorCode = (iMessageView == null || iMessageView.getMessage() == null) ? "" : this.mMessageView.getMessage().getErrorCode();
        if (!TextUtils.isEmpty(errorCode)) {
            errorCode.hashCode();
            switch (errorCode) {
                case "1001001":
                case "1001002":
                    str = LanguageKeys.TIP_CHAT_ERROR_CODE_E1001001_KEY;
                    break;
                case "1001003":
                    str = LanguageKeys.TIP_CHAT_ERROR_CODE_E1001003_KEY;
                    break;
            }
        }
        if (getContext() != null && (getContext() instanceof Activity) && !TextUtils.isEmpty(str)) {
            MaskWordManager.showDialogLimitTip((Activity) getContext(), str);
        }
        Log.e(TAG, "发送失败，失败原因:" + this.mMessageView.getMessage());
    }

    protected <T extends IMessageView> void setErrorTip(T t) {
        IMessageView iMessageView;
        if (this.mErrorTipView == null || (iMessageView = this.mMessageView) == null || iMessageView.getMessage().getErrorCode().equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001001) || this.mMessageView.getMessage().getErrorCode().equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001002) || this.mMessageView.getMessage().getErrorCode().equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001003)) {
            return;
        }
        this.mErrorTipView.setMovementMethod(LinkMovementMethod.getInstance());
        Spannable errorTip = t.getErrorTip();
        if (errorTip == null) {
            this.mErrorTipView.setVisibility(8);
        } else {
            this.mErrorTipView.setText(errorTip);
            this.mErrorTipView.setVisibility(0);
        }
    }

    protected static class MessageClickWrap implements View.OnClickListener {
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
            if (!ChatAdapter.isChoiceMode(this.adapter)) {
                View.OnClickListener onClickListener = this.listener;
                if (onClickListener != null) {
                    onClickListener.onClick(view);
                    return;
                }
                return;
            }
            ChatAdapter.setItemChecked(this.adapter, this.holder);
        }
    }
}
