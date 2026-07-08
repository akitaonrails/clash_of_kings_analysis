package com.elex.ecg.chatui.view;

import android.app.Activity;
import android.content.Context;
import android.graphics.drawable.AnimationDrawable;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.ChatQuickActionFactory;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.impl.message.VoiceMessage;
import com.elex.ecg.chatui.helper.MessageActionClick;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.MessageItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.VoiceMessageItem;
import com.elex.ecg.chatui.voice.VoicePlayer;
import net.londatiga.android.QuickAction;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MessageVoiceItemView extends MessageItemView {
    private static final String TAG = "MessageVoiceItemView";
    private ImageView mClickView;
    private View mContentContainer;
    private TextView mDurationView;
    private VoicePlayer.OnPlayListener mOnPlayListener;
    private ImageView mPlayView;
    private QuickAction quickAction;

    public MessageVoiceItemView(Context context) {
        super(context);
        this.mOnPlayListener = new VoicePlayer.OnPlayListener() { // from class: com.elex.ecg.chatui.view.MessageVoiceItemView.1
            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayFinish() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }

            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayError() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }
        };
    }

    public MessageVoiceItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mOnPlayListener = new VoicePlayer.OnPlayListener() { // from class: com.elex.ecg.chatui.view.MessageVoiceItemView.1
            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayFinish() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }

            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayError() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }
        };
    }

    public MessageVoiceItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mOnPlayListener = new VoicePlayer.OnPlayListener() { // from class: com.elex.ecg.chatui.view.MessageVoiceItemView.1
            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayFinish() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }

            @Override // com.elex.ecg.chatui.voice.VoicePlayer.OnPlayListener
            public void onPlayError() {
                MessageVoiceItemView.this.stopVoiceAnimation();
            }
        };
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_content_container);
        this.mPlayView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_content_voice_play);
        this.mDurationView = (TextView) findViewById(R.id.ecg_chatui_chat_message_content_voice_duration);
        this.mClickView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_voice_icon);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(final BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        if (t == null || !(t instanceof VoiceMessageItem)) {
            return;
        }
        VoiceMessageItem voiceMessageItem = (VoiceMessageItem) t;
        if (voiceMessageItem.getMessage() instanceof VoiceMessage) {
            final VoiceMessage voiceMessage = (VoiceMessage) voiceMessageItem.getMessage();
            if (isVersionInvalid()) {
                this.mPlayView.setVisibility(8);
                this.mDurationView.setText(LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT));
                this.mContentContainer.setOnClickListener(new MessageItemView.MessageClickWrap(baseQuickAdapter, baseViewHolder, null));
                return;
            }
            int duration = voiceMessage.getDuration() >= 1 ? voiceMessage.getDuration() : 1;
            int dimensionPixelOffset = getResources().getDimensionPixelOffset(com.elex.ecg.chatui.skin.R.dimen.ecgnc_background_chat_voice_bubble_width);
            ViewGroup.LayoutParams layoutParams = this.mContentContainer.getLayoutParams();
            layoutParams.width = dimensionPixelOffset + ((int) (((((double) UIManager.getScreenWidth()) * 0.5d) * ((double) duration)) / 60.0d));
            this.mContentContainer.setLayoutParams(layoutParams);
            voiceMessageItem.prepare();
            this.mPlayView.setVisibility(0);
            this.mDurationView.setText(duration + JSONUtils.DOUBLE_QUOTE);
            if (voiceMessage.isReceive() && !voiceMessage.isClick()) {
                this.mClickView.setVisibility(0);
            } else {
                this.mClickView.setVisibility(8);
            }
            this.mContentContainer.setOnClickListener(new MessageItemView.MessageClickWrap(baseQuickAdapter, baseViewHolder, new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.MessageVoiceItemView.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    MessageVoiceItemView.this.onPlayClick(voiceMessage);
                }
            }));
            this.mContentContainer.setOnLongClickListener(new View.OnLongClickListener() { // from class: com.elex.ecg.chatui.view.MessageVoiceItemView.3
                @Override // android.view.View.OnLongClickListener
                public boolean onLongClick(View view) {
                    if (ChatAdapter.isChoiceMode(baseQuickAdapter)) {
                        return false;
                    }
                    if (!voiceMessage.isReceive()) {
                        return true;
                    }
                    MessageVoiceItemView.this.onLongClickInterval(view);
                    return true;
                }
            });
            VoicePlayer voicePlayer = VoicePlayer.getInstance();
            if (ChatAdapter.isChoiceMode(baseQuickAdapter) || !voicePlayer.isPlaying(voiceMessage)) {
                return;
            }
            startVoiceAnimation();
        }
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        if (checkMessage()) {
            if (VoicePlayer.getInstance().isPlaying((VoiceMessage) this.mMessageView.getMessage())) {
                startVoiceAnimation();
            }
        }
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        stopVoiceAnimation();
    }

    public void onPlayClick(VoiceMessage voiceMessage) {
        SDKLog.d(TAG, "onPlayClick");
        VoicePlayer voicePlayer = VoicePlayer.getInstance();
        if (voicePlayer.isPlaying(voiceMessage)) {
            stopVoiceAnimation();
            voicePlayer.stopVoice();
        } else {
            startVoiceAnimation();
            voicePlayer.playVoice(voiceMessage, this.mOnPlayListener);
        }
        ImageView imageView = this.mClickView;
        if (imageView != null) {
            imageView.setVisibility(8);
        }
        voiceMessage.maskAsClick();
    }

    private boolean isReceive() {
        if (this.mMessageView == null || this.mMessageView.getMessage() == null) {
            return false;
        }
        return this.mMessageView.getMessage().isReceive();
    }

    private void startVoiceAnimation() {
        SDKLog.i(TAG, "startVoiceAnimation");
        ImageView imageView = this.mPlayView;
        if (imageView != null) {
            imageView.setImageResource(getAnimationResId(isReceive()));
            if (this.mPlayView.getDrawable() instanceof AnimationDrawable) {
                ((AnimationDrawable) this.mPlayView.getDrawable()).start();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopVoiceAnimation() {
        SDKLog.i(TAG, "stopVoiceAnimation");
        ImageView imageView = this.mPlayView;
        if (imageView != null) {
            if (imageView.getDrawable() instanceof AnimationDrawable) {
                ((AnimationDrawable) this.mPlayView.getDrawable()).stop();
            }
            this.mPlayView.setImageResource(getImageResId(isReceive()));
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onLongClickInterval(View view) {
        Activity activity;
        try {
            MsgItem msgItem = (MsgItem) this.mMessageView.getMessage().getMessage();
            if (!(getContext() instanceof Activity) || (activity = (Activity) getContext()) == null || activity.isFinishing() || isSoftKeyBoardShow(activity)) {
                return;
            }
            QuickAction quickAction = this.quickAction;
            if (quickAction != null) {
                quickAction.setOnActionItemClickListener(null);
            }
            QuickAction quickActionCreateQuickAction = ChatQuickActionFactory.createQuickAction(activity, msgItem);
            this.quickAction = quickActionCreateQuickAction;
            quickActionCreateQuickAction.setOnActionItemClickListener(new MessageActionClick(this, msgItem));
            this.quickAction.currentTextView = view;
            this.quickAction.show(view);
        } catch (Exception unused) {
        }
    }

    private boolean isSoftKeyBoardShow(Activity activity) {
        if (activity instanceof ChatActivity) {
            return ((ChatActivity) activity).isSoftKeyBoardShow();
        }
        if (activity instanceof ChatMainActivity) {
            return ((ChatMainActivity) activity).isSoftKeyBoardShow();
        }
        return false;
    }

    private boolean isVersionInvalid() {
        if (checkMessage() && (this.mMessageView.getMessage().getMessage() instanceof MsgItem)) {
            return ((MsgItem) this.mMessageView.getMessage().getMessage()).isVersionInvalid();
        }
        return false;
    }

    private boolean checkMessage() {
        return (this.mMessageView == null || this.mMessageView.getMessage() == null || !(this.mMessageView.getMessage() instanceof VoiceMessage)) ? false : true;
    }

    private int getAnimationResId(boolean z) {
        if (z) {
            return com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_voice_receive_play_animation;
        }
        return com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_voice_send_play_animation;
    }

    private int getImageResId(boolean z) {
        if (z) {
            return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_playing_voice_left_03;
        }
        return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_playing_voice_right_03;
    }
}
