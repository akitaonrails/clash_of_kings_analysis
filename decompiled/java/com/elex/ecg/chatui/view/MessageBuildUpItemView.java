package com.elex.ecg.chatui.view;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.os.CountDownTimer;
import android.text.method.LinkMovementMethod;
import android.util.AttributeSet;
import android.util.Pair;
import android.view.View;
import android.widget.TextView;
import androidx.core.view.ViewCompat;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.data.model.impl.message.BuildUpMessage;
import com.elex.ecg.chatui.helper.BuildUpMessageHelper;
import com.elex.ecg.chatui.helper.MessageClick;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.utils.TimeUtils;
import com.elex.ecg.chatui.view.MessageItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.BuildUpMessageItem;

/* JADX INFO: loaded from: classes3.dex */
public class MessageBuildUpItemView extends MessageItemView {
    private static final String TAG = "MessageBuildUpItemView";
    private View mContainer;
    private View mContentContainer;
    private TextView mContentView;
    private BuildUpMessageHelper mHelper;
    private CountDownTimer mTimer;
    private TextView mTipView;
    private View mTitleContainer;
    private TextView mTitleView;

    public MessageBuildUpItemView(Context context) {
        super(context);
        this.mHelper = new BuildUpMessageHelper();
    }

    public MessageBuildUpItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mHelper = new BuildUpMessageHelper();
    }

    public MessageBuildUpItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mHelper = new BuildUpMessageHelper();
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mContainer = findViewById(R.id.ecg_chatui_chat_message_container);
        this.mTitleContainer = findViewById(R.id.ecg_chatui_chat_message_content_title_container);
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_chat_message_content_title);
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_content_container);
        this.mContentView = (TextView) findViewById(R.id.ecg_chatui_chat_message_content);
        this.mTipView = (TextView) findViewById(R.id.ecg_chatui_chat_message_content_tip);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        SDKLog.d(TAG, "setMessageContent");
        if (t == null || !(t instanceof BuildUpMessageItem)) {
            return;
        }
        BuildUpMessageItem buildUpMessageItem = (BuildUpMessageItem) t;
        if (buildUpMessageItem.getMessage() instanceof BuildUpMessage) {
            this.mHelper.setMessageItem(buildUpMessageItem);
            boolean zIsExpire = this.mHelper.isExpire();
            this.mTitleView.setText(this.mHelper.getTitle(zIsExpire));
            this.mContentView.setMovementMethod(LinkMovementMethod.getInstance());
            this.mContentView.setText(this.mHelper.getContent(getContext(), this.mContentView, buildUpMessageItem.getMessage()));
            setMessageExpire(baseQuickAdapter, baseViewHolder, zIsExpire);
            MessageItemView.MessageClickWrap messageClickWrap = new MessageItemView.MessageClickWrap(baseQuickAdapter, baseViewHolder, new MessageClick(baseQuickAdapter, baseViewHolder, this, buildUpMessageItem.getMessage()));
            this.mContainer.setOnClickListener(messageClickWrap);
            this.mContentView.setOnClickListener(messageClickWrap);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setMessageExpire(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, boolean z) {
        Pair<Drawable, Drawable> background = this.mHelper.getBackground(getContext(), z);
        ViewCompat.setBackground(this.mTitleContainer, (Drawable) background.first);
        ViewCompat.setBackground(this.mContentContainer, (Drawable) background.second);
        int textColor = this.mHelper.getTextColor(getContext(), z);
        this.mTitleView.setTextColor(textColor);
        this.mContentView.setTextColor(textColor);
        if (this.mHelper.isSupportExpire()) {
            this.mTipView.setText(this.mHelper.getExpireTip(z));
            this.mTipView.setVisibility(0);
        } else {
            this.mTipView.setVisibility(8);
        }
    }

    private void startCountDownTimer(final BaseQuickAdapter baseQuickAdapter, final BaseViewHolder baseViewHolder) {
        CountDownTimer countDownTimer = new CountDownTimer(this.mHelper.getExpireDuration() * 1000, 1000L) { // from class: com.elex.ecg.chatui.view.MessageBuildUpItemView.1
            @Override // android.os.CountDownTimer
            public void onTick(long j) {
                MessageBuildUpItemView.this.mTipView.setText(TimeUtils.formatDuration(j));
            }

            @Override // android.os.CountDownTimer
            public void onFinish() {
                MessageBuildUpItemView messageBuildUpItemView = MessageBuildUpItemView.this;
                messageBuildUpItemView.setMessageExpire(baseQuickAdapter, baseViewHolder, messageBuildUpItemView.mHelper.isExpire());
            }
        };
        this.mTimer = countDownTimer;
        countDownTimer.start();
    }

    private void stopCountDownTimer() {
        CountDownTimer countDownTimer = this.mTimer;
        if (countDownTimer != null) {
            countDownTimer.cancel();
        }
    }
}
