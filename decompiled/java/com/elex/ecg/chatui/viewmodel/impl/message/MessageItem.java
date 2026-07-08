package com.elex.ecg.chatui.viewmodel.impl.message;

import android.graphics.drawable.Drawable;
import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.AvatarHelper;
import com.elex.ecg.chatui.utils.ErrorTipUtils;
import com.elex.ecg.chatui.utils.TimeUtils;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.widget.AvatarView;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public abstract class MessageItem implements IMessageView {
    public static final int BUILD_UP_RECEIVE_TYPE = 10;
    public static final int BUILD_UP_SEND_TYPE = 11;
    public static final int IMAGE_RECEIVE_TYPE = 2;
    public static final int IMAGE_SEND_TYPE = 3;
    public static final int LORD_SHOWDOWN_TYPE = 12;
    public static final int MEMBER_ATTRIBUTE = 7;
    public static final int RED_PACKAGE_RECEIVE_TYPE = 4;
    public static final int RED_PACKAGE_SEND_TYPE = 5;
    public static final int TEXT_RECEIVE_TYPE = 0;
    public static final int TEXT_SEND_TYPE = 1;
    public static final int TIP_TYPE = 6;
    public static final int VOICE_RECEIVE_TYPE = 8;
    public static final int VOICE_SEND_TYPE = 9;
    protected IMessage message;
    protected boolean showTimeTip;

    public int getItemType() {
        return 0;
    }

    public MessageItem(IMessage iMessage) {
        this.message = iMessage;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public IMessage getMessage() {
        return this.message;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean isReceive() {
        return this.message.isReceive();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean isRtl() {
        return ConfigManager.getInstance().needRTL();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean isLeft() {
        return isReceive() && !isRtl();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean showTimeTip() {
        return this.showTimeTip;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public void setShowTimeTip(boolean z) {
        this.showTimeTip = z;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public CharSequence getTimeTip() {
        return TimeUtils.getTimeToShow(this.message.getTime() * 1000);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public Spannable getName() {
        int i;
        if (SwitchManager.isEnable(Constant.ECG_CHAT_IGNORED_ASN)) {
            if (this.message.getMessage() instanceof MsgItem) {
                i = ((MsgItem) this.message.getMessage()).channelType;
            } else {
                i = this.message.getMessage() instanceof ChatChannel ? ((ChatChannel) this.message.getMessage()).channelType : -1;
            }
            if (i == 1 || i == 1003 || i == 1002) {
                return new SpannableString(this.message.getSender().getName(true));
            }
        }
        return new SpannableString(this.message.getSender().getName());
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean isSVip() {
        return this.message.getSender().isSVip();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public Spannable getVip() {
        String vip = this.message.getSender().getVip();
        if (TextUtils.isEmpty(vip)) {
            return null;
        }
        return new SpannableString(vip);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public boolean isNpc() {
        return this.message.getSender().isNpc();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public Drawable getNationalFlag() {
        try {
            IMessage iMessage = this.message;
            if (iMessage == null) {
                return null;
            }
            String nationalFlag = iMessage.getNationalFlag();
            if (TextUtils.isEmpty(nationalFlag)) {
                return null;
            }
            return SkinCompatResources.getDrawable(UIManager.getContext(), UIManager.getDrawableId(nationalFlag));
        } catch (Exception unused) {
            return null;
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public Drawable getKnightIcon() {
        try {
            IMessage iMessage = this.message;
            if (iMessage == null) {
                return null;
            }
            String knightIcon = iMessage.getKnightIcon();
            if (TextUtils.isEmpty(knightIcon)) {
                return null;
            }
            return SkinCompatResources.getDrawable(UIManager.getContext(), UIManager.getDrawableId(knightIcon));
        } catch (Exception unused) {
            return null;
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public Spannable getErrorTip() {
        return ErrorTipUtils.getErrorTip(this.message);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public int getState() {
        return this.message.getState();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            if (SwitchManager.isEnable(Constant.CHAT_SHOW_GM)) {
                AvatarHelper.setAvatar(avatarView, this.message);
            } else {
                AvatarHelper.setAvatar(avatarView, this.message.getSender());
            }
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
        AvatarHelper.showPlayer(this.message);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IMessageView
    public void prepare() {
        IMessage iMessage = this.message;
        if (iMessage != null) {
            iMessage.prepare();
        }
    }

    public static IMessageView wrap(IMessage iMessage) {
        switch (iMessage.getType()) {
            case 1:
                return new ImageMessageItem(iMessage);
            case 2:
                return new TipMessageItem(iMessage);
            case 3:
                return new RedPackageMessageItem(iMessage);
            case 4:
                return new MemberAttributeItem(iMessage);
            case 5:
                return new VoiceMessageItem(iMessage);
            case 6:
                return new BuildUpMessageItem(iMessage);
            case 7:
                return new LordShowdownMessageItem(iMessage);
            default:
                return new TextMessageItem(iMessage);
        }
    }
}
