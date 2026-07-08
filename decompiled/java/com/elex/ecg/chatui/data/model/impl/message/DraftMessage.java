package com.elex.ecg.chatui.data.model.impl.message;

import android.text.TextUtils;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.impl.conversation.Conversation;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;

/* JADX INFO: loaded from: classes3.dex */
public class DraftMessage implements IMessage<ChatChannel> {
    protected ChatChannel message;

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getDuration() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getErrorCode() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public long getErrorTime() {
        return 0L;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getKnightIcon() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getLocalPath() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getMd5() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getMessageId() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getNationalFlag() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IRecipient getRecipient() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getState() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public int getType() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getUrl() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean hasTranslated() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean isAutoTranslateEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isClick() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isEqualsMessage(IMessage iMessage) {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isExpire() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isReceive() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.ITranslate
    public boolean isTranslateEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isUnhandled() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public boolean isValid() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public void maskAsClick() {
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public void prepare() {
    }

    public DraftMessage(ChatChannel chatChannel) {
        this.message = chatChannel;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.IMessage
    public ChatChannel getMessage() {
        return this.message;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public String getContent() {
        ChatChannel chatChannel = this.message;
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.draft)) {
            return null;
        }
        return LanguageManager.getLangByKey(LanguageKeys.TIP_DRAFT) + " " + this.message.draft;
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IFriend getSender() {
        return BaseFriend.wrap(UserManager.getInstance().getCurrentUser());
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public IConversation getReceiver() {
        return new Conversation(this.message);
    }

    @Override // com.elex.ecg.chatui.data.model.IMessage
    public long getTime() {
        return this.message.draftTime / 1000;
    }
}
