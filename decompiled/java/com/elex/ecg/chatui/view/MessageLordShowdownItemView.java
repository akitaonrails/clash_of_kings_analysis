package com.elex.ecg.chatui.view;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.utils.TimeUtils;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.LordShowdownMessageItem;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class MessageLordShowdownItemView extends MessageItemView {
    private static final String TAG = "MessageLordShowdownItemView";
    private ImageView mAvatarLeftView;
    private ImageView mAvatarRightView;
    private View mCombarPowerLeftContainer;
    private TextView mCombarPowerLeftView;
    private View mCombarPowerRightContainer;
    private TextView mCombarPowerRightView;
    private View mContainer;
    private View mContentContainer;
    private TextView mContentView;
    private ImageView mIconView;
    protected TextView mNameLeftView;
    protected TextView mNameRightView;
    private ImageView mResultLeftView;
    private ImageView mResultRightView;
    private TextView mTipView;
    private TextView mTitleView;

    @Override // com.elex.ecg.chatui.view.MessageItemView
    protected <T extends IMessageView> void setPlayer(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    protected <T extends IMessageView> void setSendState(T t) {
    }

    public MessageLordShowdownItemView(Context context) {
        super(context);
    }

    public MessageLordShowdownItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MessageLordShowdownItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_title);
        this.mContainer = findViewById(R.id.ecg_chatui_chat_message_lord_showdown_container);
        this.mResultLeftView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_result_left_icon);
        this.mAvatarLeftView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_avatar_left);
        this.mCombarPowerLeftContainer = findViewById(R.id.ecg_chatui_chat_message_lord_showdown_combat_power_left_container);
        this.mCombarPowerLeftView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_combat_power_left);
        this.mNameLeftView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_name_left);
        this.mResultRightView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_result_right_icon);
        this.mAvatarRightView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_avatar_right);
        this.mCombarPowerRightContainer = findViewById(R.id.ecg_chatui_chat_message_lord_showdown_combat_power_right_container);
        this.mCombarPowerRightView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_combat_power_right);
        this.mNameRightView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_name_right);
        this.mIconView = (ImageView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_icon);
        this.mTipView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_time_tip);
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_lord_showdown_content_container);
        this.mContentView = (TextView) findViewById(R.id.ecg_chatui_chat_message_lord_showdown_content);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        final LordShowdownHelper.Entry entry;
        SDKLog.d(TAG, "setMessageContent");
        if (t == null || !(t instanceof LordShowdownMessageItem)) {
            return;
        }
        LordShowdownMessageItem lordShowdownMessageItem = (LordShowdownMessageItem) t;
        if (lordShowdownMessageItem.getMessage() == null || lordShowdownMessageItem.getMessage().getMessage() == null || !(lordShowdownMessageItem.getMessage().getMessage() instanceof MsgItem) || (entry = LordShowdownHelper.getEntry((MsgItem) lordShowdownMessageItem.getMessage().getMessage())) == null) {
            return;
        }
        this.mTitleView.setText(LordShowdownHelper.getTitle());
        setUIVisibility(entry);
        try {
            int type = entry.getType();
            if (type == 0) {
                bindBattleGiveView(entry);
            } else if (type == 1) {
                bindBattleFightView(entry);
            } else if (type == 2) {
                bindBattleEndView(entry);
            }
        } catch (Exception unused) {
        }
        this.mContainer.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.MessageLordShowdownItemView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                LordShowdownHelper.gotoGame(entry);
            }
        });
    }

    private void setUIVisibility(LordShowdownHelper.Entry entry) {
        boolean z = entry.getType() == 0;
        this.mAvatarLeftView.setVisibility(z ? 4 : 0);
        this.mCombarPowerLeftContainer.setVisibility(z ? 4 : 0);
        this.mNameLeftView.setVisibility(z ? 4 : 0);
        this.mAvatarRightView.setVisibility(z ? 4 : 0);
        this.mCombarPowerRightContainer.setVisibility(z ? 4 : 0);
        this.mNameRightView.setVisibility(z ? 4 : 0);
        this.mIconView.setVisibility(z ? 4 : 0);
        this.mTipView.setVisibility(z ? 4 : 0);
        this.mContentContainer.setVisibility(z ? 0 : 8);
        boolean z2 = 2 == entry.getType();
        this.mResultLeftView.setVisibility(z2 ? 0 : 4);
        this.mResultRightView.setVisibility(z2 ? 0 : 4);
    }

    private void bindBattleGiveView(LordShowdownHelper.Entry entry) {
        this.mContentView.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_LORD_SHOWDOWN_TIP, entry.getInitiate().getUserName(), entry.getReceive().getUserName(), entry.getLapseTime() + ""));
    }

    private void bindBattleFightView(LordShowdownHelper.Entry entry) {
        bindUserInfoView(entry);
        this.mTipView.setTextColor(SkinCompatResources.getColor(getContext(), com.elex.ecg.chatui.skin.R.color.ecg_chatui_chat_message_lord_showdown_time_start_tip_text_color));
        this.mTipView.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_LORD_SHOWDOWN_START, TimeUtils.getTimeToShow(entry.getStartTime())));
    }

    private void bindBattleEndView(LordShowdownHelper.Entry entry) {
        int i;
        int i2;
        Context context = getContext();
        if (entry.getInitiate().isVictory()) {
            i = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_message_deatch_title_icon_victory;
        } else {
            i = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_message_deatch_title_icon_defeat;
        }
        this.mResultLeftView.setImageDrawable(SkinCompatResources.getDrawable(context, i));
        Context context2 = getContext();
        if (entry.getReceive().isVictory()) {
            i2 = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_message_deatch_title_icon_victory;
        } else {
            i2 = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_message_deatch_title_icon_defeat;
        }
        this.mResultRightView.setImageDrawable(SkinCompatResources.getDrawable(context2, i2));
        bindUserInfoView(entry);
        this.mTipView.setTextColor(SkinCompatResources.getColor(getContext(), com.elex.ecg.chatui.skin.R.color.ecg_chatui_chat_message_lord_showdown_time_end_tip_text_color));
        this.mTipView.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_LORD_SHOWDOWN_END, TimeUtils.getTimeToShow(entry.getEndTime())));
    }

    private void bindUserInfoView(LordShowdownHelper.Entry entry) {
        Glide.with(getContext()).load(entry.getInitiate().getHeadUrl()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(com.elex.chatservice.R.drawable.g044).error(com.elex.chatservice.R.drawable.g044)).into(this.mAvatarLeftView);
        this.mCombarPowerLeftView.setText(entry.getInitiate().getPower());
        this.mNameLeftView.setText(entry.getInitiate().getUserName());
        Glide.with(getContext()).load(entry.getInitiate().getHeadUrl()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(com.elex.chatservice.R.drawable.g044).error(com.elex.chatservice.R.drawable.g044)).into(this.mAvatarRightView);
        this.mCombarPowerRightView.setText(entry.getReceive().getPower());
        this.mNameRightView.setText(entry.getReceive().getUserName());
    }
}
