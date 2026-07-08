package com.elex.ecg.chatui.chat;

import android.text.TextUtils;
import com.elex.chatservice.chatui.file.FileMD5;
import com.elex.chatservice.chatui.listener.MessageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatFileManager;
import com.elex.chatservice.chatui.message.CommonMessage;
import com.elex.chatservice.chatui.message.ContentInfo;
import com.elex.chatservice.chatui.message.MessageExtra;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.PresetStatement;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.MessageUtils;
import com.elex.ecg.chatui.chat.impl.RoomMessageSender;
import com.elex.ecg.chatui.chat.impl.UserMessageSender;
import com.elex.ecg.chatui.manager.MessageManager;
import java.io.File;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class MessageSenderManager {
    private static final String TAG = "MessageSenderManager";
    private RoomMessageSender roomSender;
    private UserMessageSender userSender;

    private int getPost(int i) {
        if (i == 999999) {
            return 0;
        }
        return i;
    }

    private boolean isRoomMessage(int i) {
        return i == 0 || 7 == i || 1 == i || 3 == i || 11 == i || 14 == i || 15 == i;
    }

    private boolean isUserMessage(int i) {
        return 2 == i;
    }

    private static class Instance {
        public static final MessageSenderManager instance = new MessageSenderManager();

        private Instance() {
        }
    }

    public static MessageSenderManager getInstance() {
        return Instance.instance;
    }

    private MessageSenderManager() {
        this.roomSender = new RoomMessageSender();
        this.userSender = new UserMessageSender();
    }

    public void sendPresetStatement(ChatChannel chatChannel, PresetStatement presetStatement) {
        MsgItem msgItem;
        try {
            if (!MessageManager.getInstance().check(chatChannel)) {
                throw new IllegalArgumentException("Check send message failed!!!");
            }
            ContentInfo contentInfo = new ContentInfo();
            contentInfo.setContentType(2);
            MessageExtra messageExtra = new MessageExtra();
            messageExtra.setContentInfo(contentInfo);
            messageExtra.setPost(39);
            CommonMessage commonMessage = new CommonMessage();
            commonMessage.setChannelId(chatChannel.channelID);
            commonMessage.setChannelType(chatChannel.channelType);
            commonMessage.setContent(presetStatement.getDialogId());
            commonMessage.setPost(39);
            commonMessage.setExtra(messageExtra);
            JSONObject json = commonMessage.getExtra().toJson();
            MsgItem msgItem2 = new MsgItem(UserManager.getInstance().getCurrentUserId(), true, true, chatChannel.channelType, 39, presetStatement.getDialogId(), TimeManager.getInstance().getCurrentTime());
            SDKLog.d(TAG, "sendCommonMessage extra:" + json.toString());
            String[] teamReceiveUserArray = 14 == chatChannel.channelType ? chatChannel.getTeamReceiveUserArray() : null;
            if (teamReceiveUserArray != null) {
                JSONArray jSONArray = new JSONArray();
                for (String str : teamReceiveUserArray) {
                    jSONArray.put(str);
                }
                json.put("receiveUserArray", jSONArray);
            }
            msgItem2.attachmentId = json.toString();
            if (chatChannel.msgList != null && chatChannel.msgList.size() > 0 && chatChannel.channelType != 2 && (msgItem = chatChannel.msgList.get(chatChannel.msgList.size() - 1)) != null) {
                msgItem2.sequenceId = msgItem.sequenceId + 1;
            }
            chatChannel.sendingMsgList.add(msgItem2);
            DBManager.getInstance().insertMessages(new MsgItem[]{msgItem2}, chatChannel.getChatTable());
            json.putOpt("userLang", ConfigManager.getInstance().gameLang);
            MessageManager.getInstance().printNearBy(chatChannel);
            chatChannel.addDummyMsg(msgItem2);
            chatChannel.getTimeNeedShowMsgIndex();
            MessageWrapper.notifyMessageSend(chatChannel, msgItem2);
            MessageManager.getInstance().trackSendAction(chatChannel.channelType, false, false, msgItem2);
            WebSocketManager.getInstance().sendMessageCommand("chat.room", MessageUtils.getMessageRoomId(chatChannel), commonMessage.getContent(), 0, TimeManager.getInstance().getCurrentTime(), json, (String) null, (String) null);
            MessageManager.getInstance().pintMessageSend(chatChannel);
            MessageManager.getInstance().mPreviousSendTime = System.currentTimeMillis();
            MessageWrapper.notifyMessageSend(chatChannel, msgItem2);
        } catch (Exception unused) {
            SDKLog.e(TAG, "");
        }
    }

    public void sendVoice(final ChatChannel chatChannel, String str, int i) {
        MsgItem msgItem;
        try {
            if (!MessageManager.getInstance().check(chatChannel)) {
                throw new IllegalArgumentException("Check send message failed!!!");
            }
            if (!checkFile(str)) {
                throw new IllegalArgumentException("Check send file failed!!!");
            }
            String strCalculateMD5 = FileMD5.calculateMD5(new File(str));
            int i2 = chatChannel.channelType;
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            final MsgItem msgItemCreateVoiceItem = MsgItem.createVoiceItem(i2, currentUserId, "voice", str, strCalculateMD5, i);
            if (isAllianceAll(chatChannel, currentUserId, msgItemCreateVoiceItem.post)) {
                msgItemCreateVoiceItem.post = MsgItem.MSG_TYPE_ALLIANCE_ALL;
            }
            if (chatChannel.msgList != null && chatChannel.msgList.size() > 0 && i2 != 2 && (msgItem = chatChannel.msgList.get(chatChannel.msgList.size() - 1)) != null) {
                msgItemCreateVoiceItem.sequenceId = msgItem.sequenceId + 1;
            }
            chatChannel.sendingMsgList.add(msgItemCreateVoiceItem);
            DBManager.getInstance().insertMessages(new MsgItem[]{msgItemCreateVoiceItem}, chatChannel.getChatTable());
            ChatFileManager.getInstance().uploadVoice(str, strCalculateMD5, msgItemCreateVoiceItem.localUuid, new ChatFileManager.FileUploadListener() { // from class: com.elex.ecg.chatui.chat.MessageSenderManager.1
                @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileUploadListener
                public void onUploadComplete(String str2, String str3) {
                    SDKLog.d(MessageSenderManager.TAG, "onUploadComplete fileUrl:" + str2 + ", extra:" + str3);
                    msgItemCreateVoiceItem.mediaUrl = str2;
                    DBManager.getInstance().updateMessage(msgItemCreateVoiceItem, chatChannel.getChatTable());
                    MessageSenderManager.this.sendMessage(chatChannel, msgItemCreateVoiceItem);
                }

                @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileUploadListener
                public void onUploadError(String str2, String str3) {
                    SDKLog.d(MessageSenderManager.TAG, "onUploadError message:" + str2 + ", extra:" + str3);
                    msgItemCreateVoiceItem.sendState = 1;
                    DBManager.getInstance().updateMessage(msgItemCreateVoiceItem, chatChannel.getChatTable());
                }
            });
            MessageWrapper.notifyMessageSend(chatChannel, msgItemCreateVoiceItem);
        } catch (Exception unused) {
            SDKLog.e(TAG, "sendVoice err:");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void sendMessage(ChatChannel chatChannel, MsgItem msgItem) {
        MessageManager.getInstance().printNearBy(chatChannel);
        chatChannel.addDummyMsg(msgItem);
        chatChannel.getTimeNeedShowMsgIndex();
        MessageWrapper.notifyMessageSend(chatChannel, msgItem);
        MessageManager.getInstance().trackSendAction(chatChannel.channelType, false, false, msgItem);
        MessageManager.getInstance().getMessage(chatChannel, msgItem);
        if (ChannelUtils.isRandomChat(chatChannel.channelType)) {
            if (ChatServiceController.randomChatEnable) {
                sendRoomVoiceMessage(chatChannel, msgItem);
            }
        } else if (isRoomMessage(chatChannel.channelType)) {
            sendRoomVoiceMessage(chatChannel, msgItem);
        } else if (isUserMessage(chatChannel.channelType)) {
            sendUserVoiceMessage(chatChannel, msgItem);
        }
        MessageManager.getInstance().pintMessageSend(chatChannel);
        MessageManager.getInstance().mPreviousSendTime = System.currentTimeMillis();
    }

    private void sendRoomVoiceMessage(ChatChannel chatChannel, MsgItem msgItem) {
        sendRoomMessage(MessageUtils.getMessageRoomId(chatChannel), msgItem.msg, msgItem.sendLocalTime, msgItem.post, MessageUtils.getMessageType(msgItem.post), ConfigManager.getInstance().gameLang, msgItem.mediaUrl, msgItem.mediaMd5, msgItem.mediaDuration);
    }

    private void sendUserVoiceMessage(ChatChannel chatChannel, MsgItem msgItem) {
        sendUserMessage(ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), msgItem.msg, msgItem.sendLocalTime, getPost(msgItem.post), getType(chatChannel), ConfigManager.getInstance().gameLang, msgItem.mediaUrl, msgItem.mediaMd5, msgItem.mediaDuration);
    }

    private void sendRoomMessage(String str, String str2, long j, int i, int i2, String str3, String str4, String str5, int i3) {
        this.roomSender.sendVoice(str, str2, j, i, i2, str3, str4, str5, i3);
    }

    private void sendUserMessage(String str, String str2, long j, int i, int i2, String str3, String str4, String str5, int i3) {
        this.userSender.sendVoice(str, str2, j, i, i2, str3, str4, str5, i3);
    }

    private boolean isAtMessage(String str) {
        return !TextUtils.isEmpty(str);
    }

    private int getContactMode(ChatChannel chatChannel) {
        if (chatChannel.isModChannel()) {
            return 1;
        }
        if (chatChannel.isDriftingBottleChannel()) {
            return 2;
        }
        return chatChannel.isNearbyChannel() ? 3 : 0;
    }

    private int getType(ChatChannel chatChannel) {
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
        if (!TextUtils.isEmpty(actualUidFromChannelId) && actualUidFromChannelId.equals(currentUserId)) {
            return 20;
        }
        int contactMode = getContactMode(chatChannel);
        if (contactMode == 0) {
            return 1;
        }
        if (contactMode == 1) {
            return 2;
        }
        if (contactMode == 2) {
            return 3;
        }
        return contactMode == 3 ? 4 : 0;
    }

    private boolean isAllianceAll(ChatChannel chatChannel, String str, int i) {
        return chatChannel.channelType == 2 && i == 0 && ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID).equals(str);
    }

    private boolean checkFile(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        File file = new File(str);
        return file.exists() && file.isFile();
    }
}
