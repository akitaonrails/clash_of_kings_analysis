package com.elex.ecg.chatui.data.model.impl.conversation;

import android.text.TextUtils;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.impl.BaseRecipient;
import com.elex.ecg.chatui.language.LanguageManager;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GlobalConversation extends BaseConversation {
    private static String sConversationId;

    public GlobalConversation(ChatChannel chatChannel) {
        this(chatChannel, true);
    }

    public GlobalConversation(ChatChannel chatChannel, boolean z) {
        this(chatChannel, z, false);
    }

    public GlobalConversation(ChatChannel chatChannel, boolean z, boolean z2) {
        super(chatChannel, z, z2);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public int getType() {
        refreshConversation();
        return 6;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public String getId() {
        return BaseConversation.ID_GLOBAL;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public ChatChannel getConversation() {
        refreshConversation();
        return super.getConversation();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public IRecipient getRecipient() {
        refreshConversation();
        return new BaseRecipient.Recipient(LanguageManager.getLangKey("132281"));
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnread() {
        refreshConversation();
        return super.hasUnread();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public int getUnreadCount() {
        refreshConversation();
        return super.getUnreadCount();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean hasMoreData() {
        refreshConversation();
        return super.hasMoreData();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean hasDraft() {
        refreshConversation();
        return super.hasMoreData();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public String getDraft() {
        refreshConversation();
        return super.getDraft();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public List<InputAtContent> getDraftAtList() {
        refreshConversation();
        return super.getDraftAtList();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void saveDraft(String str, List<InputAtContent> list) {
        refreshConversation();
        super.saveDraft(str, list);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public List<IFriend> getAtList() {
        refreshConversation();
        return super.getAtList();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public IMessage getLastMessage() {
        refreshConversation();
        return super.getLastMessage();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public IMessage getUnreadMessage() {
        refreshConversation();
        return super.getUnreadMessage();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public List<IMessage> getMessages() {
        refreshConversation();
        return super.getMessages();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean markAsRead() {
        refreshConversation();
        return super.markAsRead();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean delete() {
        refreshConversation();
        return super.delete();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean isSendEnable() {
        refreshConversation();
        return super.isSendEnable();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public boolean isSingle() {
        refreshConversation();
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public String getSendHint() {
        refreshConversation();
        return super.getSendHint();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str) {
        refreshConversation();
        super.sendMessage(str);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str, List<InputAtContent> list) {
        refreshConversation();
        super.sendMessage(str, list);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, boolean z) {
        refreshConversation();
        super.sendHornMessage(str, z);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, List<InputAtContent> list, boolean z) {
        refreshConversation();
        super.sendHornMessage(str, list, z);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public void sendEmoji(Emoji emoji) {
        refreshConversation();
        super.sendEmoji(emoji);
    }

    private void refreshConversation() {
        ChatChannel channel = ChannelManager.getInstance().getChannel(12, getConversationId());
        if (channel != null) {
            this.conversation = channel;
        }
    }

    public static boolean hasConversation() {
        return !TextUtils.isEmpty(getConversationId());
    }

    public static String getConversationId() {
        if (WebSocketManager.GROUP_RANDOM_GLOBAL.equals(WebSocketManager.globalRandomGroup) && !TextUtils.isEmpty(WebSocketManager.globalRandomRoomId)) {
            sConversationId = WebSocketManager.globalRandomRoomId;
        }
        return sConversationId;
    }
}
