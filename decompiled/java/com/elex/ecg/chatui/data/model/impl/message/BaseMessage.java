package com.elex.ecg.chatui.data.model.impl.message;

import android.text.TextUtils;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.MessageType;
import com.elex.ecg.chatui.data.model.impl.conversation.Conversation;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseMessage implements IMessage<MsgItem> {
    public static final int STATE_FAILED = 1;
    public static final int STATE_READ = 1;
    public static final int STATE_SENDING = 0;
    public static final int STATE_SUCCESS = 2;
    public static final int STATE_UNREAD = 0;
    protected MsgItem message;

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IRecipient getRecipient() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isExpire() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isValid() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public void prepare() {
    }

    public BaseMessage(MsgItem msgItem) {
        this.message = msgItem;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getType() {
        return MessageType.wrapMessageType(this.message);
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getMessageId() {
        MsgItem msgItem = this.message;
        if (msgItem != null) {
            if (msgItem.isSelfMsg()) {
                return this.message.sendLocalTime + "";
            }
            return this.message.createTime + "";
        }
        return toString();
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.IMessage
    public MsgItem getMessage() {
        return this.message;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getContent() {
        if (this.message == null) {
            return "";
        }
        if (getType() == 3) {
            this.message.handleRedPackageFinishState();
            if (TextUtils.isEmpty(this.message.translateMsg)) {
                return this.message.msg;
            }
            return this.message.translateMsg;
        }
        return this.message.msg;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IFriend getSender() {
        return BaseFriend.wrap(UserManager.getInstance().getUser(this.message.uid));
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IConversation getReceiver() {
        return new Conversation(this.message.chatChannel);
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getState() {
        return this.message.sendState;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isReceive() {
        return !this.message.isSelfMsg();
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getNationalFlag() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return null;
        }
        return msgItem.getBannerIcon();
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getKnightIcon() {
        int knightLevel;
        if (this.message == null || ConfigManager.getInstance().getChatSetting().getKnightShowIconMap(Integer.toString(this.message.channelType)) != 1 || (knightLevel = getSender().getKnightLevel()) == -1) {
            return null;
        }
        return "knight_lit_" + knightLevel;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public long getTime() {
        int i;
        if (this.message.createTime > 0) {
            i = this.message.createTime;
        } else {
            i = this.message.sendLocalTime;
        }
        return i;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getErrorCode() {
        return this.message.sendErrorCode;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public long getErrorTime() {
        return this.message.sendErrorBanTime;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getLocalPath() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return null;
        }
        return msgItem.localFilePath;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getUrl() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return null;
        }
        return msgItem.mediaUrl;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getMd5() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return null;
        }
        return msgItem.mediaMd5;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isUnhandled() {
        MsgItem msgItem = this.message;
        if (msgItem == null || msgItem.isSelfMsg() || !this.message.isRedPackageMessage()) {
            return false;
        }
        return this.message.messageState == 1 || this.message.messageState < 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isClick() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return false;
        }
        return msgItem.isClicked;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public void maskAsClick() {
        MsgItem msgItem = this.message;
        if (msgItem != null) {
            msgItem.maskAsClick();
        }
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getDuration() {
        MsgItem msgItem = this.message;
        if (msgItem == null) {
            return 0;
        }
        return msgItem.mediaDuration;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isEqualsMessage(IMessage iMessage) {
        return MessageHelper.isEqualMessage(this, iMessage);
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean isTranslateEnable() {
        return TranslateHelper.isTranslateEnable(this.message);
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean isAutoTranslateEnable() {
        return TranslateHelper.isAutoTranslateEnable(this.message);
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean hasTranslated() {
        return TranslateHelper.hasTranslated(this.message);
    }

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj == null || getClass() != obj.getClass()) {
            return false;
        }
        BaseMessage baseMessage = (BaseMessage) obj;
        if (this.message == baseMessage.message) {
            return true;
        }
        return MessageHelper.isEqualMessage(this, baseMessage);
    }

    public int hashCode() {
        return this.message.hashCode();
    }

    public static void sort(List<IMessage> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        Collections.sort(list, new MessageComparator());
    }

    public static IMessage wrap(MsgItem msgItem) {
        if (msgItem != null) {
            int i = msgItem.post;
            if (i == 9 || i == 31 || i == 41 || i == 43) {
                return new BuildUpMessage(msgItem);
            }
            if (i == 501) {
                return new VoiceMessage(msgItem);
            }
        }
        return new Message(msgItem);
    }

    public static IMessage wrapLastMessage(MsgItem msgItem) {
        return new LastMessage(msgItem);
    }

    public static IMessage wrapDraftMessage(ChatChannel chatChannel) {
        return new DraftMessage(chatChannel);
    }
}
