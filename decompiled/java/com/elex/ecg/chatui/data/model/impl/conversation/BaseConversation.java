package com.elex.ecg.chatui.data.model.impl.conversation;

import android.text.TextUtils;
import com.elex.chatservice.chatui.helper.BlockHelper;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.InputDraft;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.PresetStatement;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.ecg.chatui.chat.MessageSenderManager;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.impl.BaseRecipient;
import com.elex.ecg.chatui.data.model.impl.friend.Friend;
import com.elex.ecg.chatui.data.model.impl.message.BaseMessage;
import com.elex.ecg.chatui.data.model.impl.message.MessageHelper;
import com.elex.ecg.chatui.data.utils.WrapUtils;
import com.elex.ecg.chatui.manager.MessageManager;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class BaseConversation implements IConversation<ChatChannel> {
    public static final String ID_GLOBAL = "global_conversation_id";
    public static final String ID_LOCAL = "local_conversation_id";
    public static final String ID_SYSTEM = "system_conversation_id";
    public static final String ID_SYSTEM_ALLIANCE = "alliance_system_conversation_id";
    public static final String ID_SYSTEM_COUNTRY = "country_system_conversation_id";
    private static final String TAG = "BaseConversation";
    protected ChatChannel conversation;
    protected boolean hasAtMessage;
    protected boolean hasMoreData;

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getUnreadAtMessage() {
        return null;
    }

    public BaseConversation(ChatChannel chatChannel) {
        this(chatChannel, true);
    }

    public BaseConversation(ChatChannel chatChannel, boolean z) {
        this(chatChannel, z, false);
    }

    public BaseConversation(ChatChannel chatChannel, boolean z, boolean z2) {
        this.conversation = chatChannel;
        this.hasMoreData = z;
        this.hasAtMessage = z2;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public int getType() {
        return ConversationType.wrapConversationType(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getId() {
        ChatChannel chatChannel = this.conversation;
        return chatChannel == null ? "" : chatChannel.channelID;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.IConversation
    public ChatChannel getConversation() {
        return this.conversation;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IRecipient getRecipient() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return new BaseRecipient.Recipient("");
        }
        if (chatChannel.isUserChatChannel()) {
            String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(this.conversation.channelID);
            UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
            if (user == null) {
                user = new UserInfo(actualUidFromChannelId);
            }
            return new BaseRecipient.SingleRecipient(new Friend(user));
        }
        return new BaseRecipient.Recipient(this.conversation.nameText);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnread() {
        return getUnreadCount() > 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public int getUnreadCount() {
        getType();
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return 0;
        }
        return chatChannel.unreadCount;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnreadAtMessage() {
        return this.hasAtMessage;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasUnhandledRPMessage() {
        return !getUnhandledRPMessage().isEmpty();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasMoreData() {
        return this.hasMoreData;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean hasDraft() {
        if (this.conversation == null) {
            return false;
        }
        return !TextUtils.isEmpty(r0.draft);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getDraft() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return null;
        }
        return chatChannel.draft;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<InputAtContent> getDraftAtList() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return null;
        }
        return chatChannel.draftAt;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void saveDraft(String str, List<InputAtContent> list) {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel != null) {
            chatChannel.draft = str;
            this.conversation.draftAt = list;
            if (this.conversation.inputDraft == null) {
                this.conversation.inputDraft = new InputDraft();
            }
            this.conversation.inputDraft.setDraft(this.conversation.draft);
            this.conversation.inputDraft.setInputAt(this.conversation.draftAt);
            this.conversation.draftTime = TimeManager.getInstance().getCurrentTimeMS();
            DBManager.getInstance().updateChannel(this.conversation);
        }
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IFriend> getAtList() {
        return MessageHelper.getAtList(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getLastMessage() {
        return MessageHelper.getLastMessage(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public IMessage getUnreadMessage() {
        int unreadCount;
        if (this.conversation == null || (unreadCount = getUnreadCount()) <= 0) {
            return null;
        }
        for (int size = this.conversation.msgList.size() - 1; size >= 0; size--) {
            MsgItem msgItem = this.conversation.msgList.get(size);
            if (msgItem != null && !msgItem.isSelfMsg() && unreadCount - 1 == 0) {
                return BaseMessage.wrap(msgItem);
            }
        }
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IMessage> getUnhandledRPMessage() {
        return MessageHelper.getUnhandledRPMessage(getType());
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public List<IMessage> getMessages() {
        return MessageHelper.getMessages(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean markAsRead() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return true;
        }
        chatChannel.markAsRead();
        return true;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean delete() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel == null) {
            return true;
        }
        MessageHelper.deleteConversation(chatChannel);
        return true;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean deleteEnable() {
        return getType() == 3 || getType() == 4 || getType() == 7;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isSendEnable() {
        return MessageManager.getInstance().isSendEnable();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isHornEnable() {
        return MessageHelper.isHornEnable(getType());
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isVoiceEnable() {
        return MessageHelper.isVoiceEnable(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isRedPackageEnable() {
        return MessageHelper.isRedPackageEnable(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public String getSendHint() {
        return MessageManager.getInstance().getSendHint();
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str) {
        MessageManager.getInstance().sendMessage(this.conversation, str);
        saveDraft(null, null);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendMessage(String str, List<InputAtContent> list) {
        MessageManager.getInstance().sendMessageWithAt(this.conversation, str, list);
        saveDraft(null, null);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, boolean z) {
        MessageManager.getInstance().sendHornMessage(this.conversation, str, z);
        saveDraft(null, null);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendHornMessage(String str, List<InputAtContent> list, boolean z) {
        MessageManager.getInstance().sendHornMessageWithAt(this.conversation, str, list, z);
        saveDraft(null, null);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendEmoji(Emoji emoji) {
        MessageManager.getInstance().sendEmoji(this.conversation, emoji);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendVoice(String str, int i) {
        MessageSenderManager.getInstance().sendVoice(this.conversation, str, i);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public void sendPresetStatement(PresetStatement presetStatement) {
        MessageSenderManager.getInstance().sendPresetStatement(this.conversation, presetStatement);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isSingle() {
        return WrapUtils.isSingleChat(this.conversation);
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isBlock() {
        if (getType() == 3) {
            return BlockHelper.isBlock(this.conversation);
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversation
    public boolean isMod() {
        ChatChannel chatChannel = this.conversation;
        if (chatChannel != null) {
            return chatChannel.isModChannel();
        }
        return false;
    }

    public static void sort(List<IConversation> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        Collections.sort(list, new ConversationComparator());
    }

    public static IConversation wrap(ChatChannel chatChannel, boolean z) {
        return wrap(chatChannel, z, false);
    }

    public static IConversation wrap(ChatChannel chatChannel, boolean z, boolean z2) {
        int iWrapConversationType = ConversationType.wrapConversationType(chatChannel);
        if (iWrapConversationType == 1) {
            return new CountryConversion(chatChannel, z, z2);
        }
        if (iWrapConversationType == 2) {
            return new AllianceConversation(chatChannel, z, z2);
        }
        switch (iWrapConversationType) {
            case 8:
                return new BattleConversion(chatChannel, z, z2);
            case 9:
                return new KnightTeamConversation(chatChannel, z, z2);
            case 10:
                return new WorldChpTeamConversation(chatChannel, z, z2);
            default:
                return new Conversation(chatChannel, z, z2);
        }
    }
}
