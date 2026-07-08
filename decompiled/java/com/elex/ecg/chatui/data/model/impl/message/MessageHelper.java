package com.elex.ecg.chatui.data.model.impl.message;

import android.text.TextUtils;
import com.elex.chatservice.chatui.database.ChatDBManager;
import com.elex.chatservice.chatui.listener.MessageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.dot.RedPackageDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.MessageUtils;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class MessageHelper {
    private static final String TAG = "MessageHelper";

    private static boolean isNull(Object obj) {
        return obj == null;
    }

    public static <E> E getLastMessage(List<E> list) {
        if (list != null) {
            try {
                if (!list.isEmpty()) {
                    return list.get(list.size() - 1);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getLastMessage err:", e);
            }
        }
        return null;
    }

    public static List<IFriend> getAtList(ChatChannel chatChannel) {
        List<UserInfo> atListForChannel;
        ArrayList arrayList = new ArrayList();
        try {
            atListForChannel = getAtListForChannel(chatChannel);
        } catch (Exception e) {
            SDKLog.e(TAG, "getAtList err:", e);
        }
        if (atListForChannel != null && !atListForChannel.isEmpty()) {
            for (UserInfo userInfo : atListForChannel) {
                if (userInfo != null && !TextUtils.isEmpty(userInfo.uid) && !userInfo.uid.equals(UserManager.getInstance().getCurrentUserId())) {
                    arrayList.add(BaseFriend.wrap(userInfo, true));
                }
            }
            return arrayList;
        }
        return arrayList;
    }

    private static List<UserInfo> getAtListForChannel(ChatChannel chatChannel) {
        ArrayList arrayList = new ArrayList();
        if (chatChannel != null && MessageUtils.isSupportAtMessage(chatChannel.channelType)) {
            if (chatChannel.channelType == 0) {
                arrayList.addAll(UserManager.getInstance().getCurrentCountryLoadUser());
            } else if (1 == chatChannel.channelType) {
                arrayList.addAll(UserManager.getInstance().getAllianceAtMemberList());
            } else {
                Iterator<String> it = chatChannel.memberUidArray.iterator();
                while (it.hasNext()) {
                    arrayList.add(UserManager.getInstance().getUser(it.next()));
                }
            }
        }
        return arrayList;
    }

    public static List<IMessage> getMessages(ChatChannel chatChannel) {
        ArrayList arrayList = new ArrayList();
        if (chatChannel == null) {
            return arrayList;
        }
        try {
            List<MsgItem> sendMessage = getSendMessage(chatChannel);
            if (chatChannel.msgList != null) {
                for (MsgItem msgItem : chatChannel.msgList) {
                    if (msgItem != null && !TextUtils.isEmpty(msgItem.msg) && !isMessageFiler(chatChannel, msgItem) && (SwitchManager.isEnable(Constant.CHAT_SHOW_EXPIRED_MESSAGE) || !msgItem.isExpire())) {
                        arrayList.add(BaseMessage.wrap(msgItem));
                        removeHasSendMessage(sendMessage, msgItem);
                    }
                }
            }
            BaseMessage.sort(arrayList);
            ArrayList arrayList2 = new ArrayList(sendMessage.size());
            for (MsgItem msgItem2 : sendMessage) {
                if (msgItem2 != null && !TextUtils.isEmpty(msgItem2.msg) && (SwitchManager.isEnable(Constant.CHAT_SHOW_EXPIRED_MESSAGE) || !msgItem2.isExpire())) {
                    arrayList2.add(BaseMessage.wrap(msgItem2));
                }
            }
            BaseMessage.sort(arrayList2);
            arrayList.addAll(arrayList2);
        } catch (Exception e) {
            SDKLog.e(TAG, "getMessages err:" + e);
        }
        return arrayList;
    }

    public static List<IMessage> getUnhandledRPMessage(int i) {
        MsgItem value;
        if (i != 1 && i != 2) {
            return new ArrayList();
        }
        int channelType = ConversationType.toChannelType(i);
        Map<String, MsgItem> unHandleRedPackageMap = ChannelManager.getInstance().getUnHandleRedPackageMap();
        ArrayList arrayList = new ArrayList();
        if (unHandleRedPackageMap != null) {
            try {
                for (Map.Entry<String, MsgItem> entry : unHandleRedPackageMap.entrySet()) {
                    if (entry != null && (value = entry.getValue()) != null && value.channelType == channelType && !value.isSelfMsg()) {
                        value.handleRedPackageFinishState();
                        if (value.messageState == 1 || value.messageState < 0) {
                            arrayList.add(BaseMessage.wrap(value));
                        }
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getUnhandledRPMessage err:", e);
            }
        }
        return arrayList;
    }

    private static void removeHasSendMessage(List<MsgItem> list, MsgItem msgItem) {
        Iterator<MsgItem> it = list.iterator();
        while (it.hasNext()) {
            if (isEqualMessage(it.next(), msgItem)) {
                it.remove();
            }
        }
    }

    private static List<MsgItem> getSendMessage(ChatChannel chatChannel) {
        ArrayList arrayList = new ArrayList();
        try {
            if (chatChannel.sendingMsgList != null) {
                for (MsgItem msgItem : chatChannel.sendingMsgList) {
                    if (msgItem != null && !TextUtils.isEmpty(msgItem.msg) && !isMessageFiler(chatChannel, msgItem)) {
                        arrayList.add(msgItem);
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "getSendMessage err:" + e);
        }
        return arrayList;
    }

    private static boolean isMessageFiler(ChatChannel chatChannel, MsgItem msgItem) {
        return SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW) ? (chatChannel == null || chatChannel.channelType == 1 || chatChannel.channelType == 0 || chatChannel.channelType == 10 || chatChannel.channelType == 8 || msgItem == null || ChatDBManager.isMessageNormalFiler(msgItem.post, chatChannel.channelType)) ? false : true : (chatChannel == null || 14 != chatChannel.channelType || msgItem == null || ChatDBManager.isKnightTeam(msgItem.post, chatChannel.channelType)) ? false : true;
        return false;
    }

    public static IMessage getLastMessage(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return null;
        }
        try {
        } catch (Exception e) {
            SDKLog.e(TAG, "getLastMessage err:" + e);
        }
        if (!TextUtils.isEmpty(chatChannel.draft)) {
            return BaseMessage.wrapDraftMessage(chatChannel);
        }
        List<IMessage> messages = getMessages(chatChannel);
        if (messages != null && !messages.isEmpty()) {
            return messages.get(messages.size() - 1);
        }
        return null;
    }

    public static boolean isHornEnable(int i) {
        if (SwitchManager.isEnable(Constant.CHAT_HORN_SHOW)) {
            if (i == 1) {
                return true;
            }
            if (i == 8 && !ChatServiceController.isEatChickenBattle()) {
                return true;
            }
        }
        return false;
    }

    public static boolean isVoiceEnable(ChatChannel chatChannel) {
        if (chatChannel == null || SwitchManager.isDisable(Constant.CHAT_VOICE_MESSAGE_SUPPORT)) {
            return false;
        }
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        if (SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW)) {
            return chatSetting.getEnableSendAudio(String.valueOf(chatChannel.channelType)) == 1;
        }
        if (chatChannel.isCountryChannel() || 11 == chatChannel.channelType) {
            return SwitchManager.isEnable(Constant.CHAT_COUNTRY_VOICE_MESSAGE_SUPPORT);
        }
        if (chatChannel.isAllianceChannel()) {
            return SwitchManager.isEnable(Constant.CHAT_ALLIANCE_VOICE_MESSAGE_SUPPORT);
        }
        if (chatChannel.isModChannel()) {
            return SwitchManager.isEnable(Constant.CHAT_SINGLE_MOD_VOICE_MESSAGE_SUPPORT);
        }
        if (chatChannel.isUserChatChannel()) {
            return SwitchManager.isEnable(Constant.CHAT_SINGLE_VOICE_MESSAGE_SUPPORT);
        }
        if (3 == chatChannel.channelType) {
            return SwitchManager.isEnable(Constant.CHAT_GROUP_VOICE_MESSAGE_SUPPORT);
        }
        return false;
    }

    public static boolean isRedPackageEnable(ChatChannel chatChannel) {
        try {
            boolean zIsRedPackageEnable = RedPackageManager.getInstance().isRedPackageEnable(chatChannel);
            RedPackageDot.sendRedEnvelopeSwitch(zIsRedPackageEnable);
            return zIsRedPackageEnable;
        } catch (Exception unused) {
            return false;
        }
    }

    public static boolean deleteConversation(ChatChannel chatChannel) {
        try {
            if (chatChannel == null) {
                throw new IllegalArgumentException("Conversation is null!");
            }
            if (chatChannel.channelType == 2) {
                return deleteSingleConversation(chatChannel);
            }
            if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                return deleteGroupConversation(chatChannel);
            }
            return false;
        } catch (Exception e) {
            SDKLog.e(TAG, "deleteConversation err:", e);
            return false;
        }
    }

    private static boolean deleteSingleConversation(ChatChannel chatChannel) {
        if (chatChannel != null) {
            int i = 2;
            if (chatChannel.channelType == 2) {
                String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                if (!chatChannel.isModChannel()) {
                    if (chatChannel.isDriftingBottleChannel()) {
                        i = 3;
                    } else {
                        i = chatChannel.isNearbyChannel() ? 4 : 1;
                    }
                }
                ChannelManager.getInstance().deleteChannel(chatChannel);
                WebSocketManager.getInstance().deleteUserMessage(actualUidFromChannelId, i);
                MessageWrapper.getInstance().onMessageDelete(chatChannel.channelID, chatChannel.channelType);
            }
        }
        return false;
    }

    private static boolean deleteGroupConversation(ChatChannel chatChannel) {
        if (chatChannel != null && (chatChannel.channelType == 3 || chatChannel.channelType == 11)) {
            String messageRoomId = MessageUtils.getMessageRoomId(chatChannel);
            ChannelManager.getInstance().deleteChannel(chatChannel);
            WebSocketManager.getInstance().deleteRoomMessage(messageRoomId);
            MessageWrapper.getInstance().onMessageDelete(chatChannel.channelID, chatChannel.channelType);
        }
        return false;
    }

    public static boolean isEqualMessage(IMessage iMessage, IMessage iMessage2) {
        if (isNull(iMessage) | isNull(iMessage2)) {
            return isNull(iMessage) & isNull(iMessage2);
        }
        Object message = iMessage.getMessage();
        Object message2 = iMessage2.getMessage();
        if (isNull(message) | isNull(message2)) {
            return isNull(message) & isNull(message2);
        }
        if (isMsgItem(message) & isMsgItem(message2)) {
            return isEqualMessage((MsgItem) message, (MsgItem) message2);
        }
        return message.equals(message2);
    }

    private static boolean isEqualMessage(MsgItem msgItem, MsgItem msgItem2) {
        if (isNull(msgItem) | isNull(msgItem2)) {
            return isNull(msgItem) & isNull(msgItem2);
        }
        if ((msgItem.isSelfMsg() ^ msgItem2.isSelfMsg()) || msgItem.sendLocalTime != msgItem2.sendLocalTime) {
            return false;
        }
        if (TextUtils.isEmpty(msgItem.msg)) {
            return TextUtils.isEmpty(msgItem2.msg);
        }
        return msgItem.msg.equals(msgItem2.msg);
    }

    private static boolean isMsgItem(Object obj) {
        return obj != null && (obj instanceof MsgItem);
    }
}
