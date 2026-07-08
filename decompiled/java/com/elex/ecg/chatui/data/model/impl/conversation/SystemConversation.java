package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.impl.message.BaseMessage;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class SystemConversation implements IConversation {
    private IConversation<ChatChannel> allianceSys;
    private IConversation<ChatChannel> countrySys;

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean deleteEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IFriend> getAtList() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public Object getConversation() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getDraft() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<InputAtContent> getDraftAtList() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IRecipient getRecipient() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getSendHint() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public int getType() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IMessage> getUnhandledRPMessage() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getUnreadAtMessage() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public int getUnreadCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getUnreadMessage() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasDraft() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnhandledRPMessage() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnreadAtMessage() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isBlock() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isHornEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isMod() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isRedPackageEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isSendEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isSingle() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isVoiceEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void saveDraft(String str, List list) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendEmoji(Emoji emoji) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, List list, boolean z) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, boolean z) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str, List list) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendPresetStatement(PresetStatement presetStatement) {
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendVoice(String str, int i) {
    }

    public SystemConversation(IConversation iConversation, IConversation iConversation2) {
        this.countrySys = iConversation;
        this.allianceSys = iConversation2;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getId() {
        return BaseConversation.ID_SYSTEM;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnread() {
        return this.countrySys.hasUnread() || this.allianceSys.hasUnread();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasMoreData() {
        return this.countrySys.hasMoreData() || this.allianceSys.hasMoreData();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getLastMessage() {
        IMessage lastMessage = this.countrySys.getLastMessage();
        IMessage lastMessage2 = this.allianceSys.getLastMessage();
        return lastMessage == null ? lastMessage2 : (lastMessage2 != null && lastMessage.getTime() <= lastMessage2.getTime()) ? lastMessage2 : lastMessage;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IMessage> getMessages() {
        ArrayList arrayList = new ArrayList(this.countrySys.getMessages().size() + this.allianceSys.getMessages().size());
        arrayList.addAll(this.countrySys.getMessages());
        arrayList.addAll(this.allianceSys.getMessages());
        BaseMessage.sort(arrayList);
        return arrayList;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean markAsRead() {
        return this.countrySys.markAsRead() && this.allianceSys.markAsRead();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean delete() {
        return this.countrySys.delete() && this.allianceSys.delete();
    }
}
