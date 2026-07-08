package com.elex.chatservice.chatui.helper;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.message.CommonMessage;
import com.elex.chatservice.chatui.message.MessageExtra;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.MessageUtils;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class CommonMessageHelper {
    private static final String TAG = "CommonMessageHelper";

    public static boolean isCommonMessage(MsgItem msgItem) {
        return msgItem != null && (msgItem.isCommonMsg() || msgItem.isCommonSysMsg());
    }

    public static boolean isSupportCommonMessage(MsgItem msgItem) {
        return MsgItem.isSupportCommonMsg() && isCommonMessage(msgItem);
    }

    public static boolean isGameShare(MsgItem msgItem) {
        return msgItem != null && msgItem.isGameShareMessage();
    }

    public static boolean isSupportGameMessage(MsgItem msgItem) {
        return MsgItem.isSupportGameShare() && isGameShare(msgItem);
    }

    private static boolean isSupport(MsgItem msgItem) {
        return isSupportCommonMessage(msgItem) || isSupportGameMessage(msgItem);
    }

    public static boolean isCommonHorn(MsgItem msgItem) {
        MessageExtra messageExtra;
        return isSupportCommonMessage(msgItem) && (messageExtra = msgItem.getMessageExtra()) != null && messageExtra.isShowHorn();
    }

    public static boolean hasBubbleImage(MsgItem msgItem) {
        if (!isSupport(msgItem)) {
            return false;
        }
        MessageExtra messageExtra = msgItem.getMessageExtra();
        if (messageExtra.hasClicked() && messageExtra.hasClickBubbleImage()) {
            return true;
        }
        return messageExtra != null && messageExtra.hasBubbleImage();
    }

    public static String getBubbleImage(MsgItem msgItem) {
        MessageExtra messageExtra;
        if (!isSupport(msgItem) || (messageExtra = msgItem.getMessageExtra()) == null) {
            return null;
        }
        if (messageExtra.hasClicked() && messageExtra.hasClickBubbleImage()) {
            String clickBubbleImage = messageExtra.getClickBubbleImage();
            if (msgItem.isSelfMsg()) {
                return clickBubbleImage.replace("{isSelfMessage}", "right");
            }
            return clickBubbleImage.replace("{isSelfMessage}", ViewHierarchyConstants.DIMENSION_LEFT_KEY);
        }
        if (!messageExtra.hasBubbleImage()) {
            return null;
        }
        String bubbleImage = messageExtra.getBubbleImage();
        if (msgItem.isSelfMsg()) {
            return bubbleImage.replace("{isSelfMessage}", "right");
        }
        return bubbleImage.replace("{isSelfMessage}", ViewHierarchyConstants.DIMENSION_LEFT_KEY);
    }

    public static String getBubbleName(MsgItem msgItem) {
        int iLastIndexOf;
        String bubbleImage = getBubbleImage(msgItem);
        if (!TextUtils.isEmpty(bubbleImage) && (iLastIndexOf = bubbleImage.lastIndexOf("/")) >= 0 && iLastIndexOf <= bubbleImage.length() - 1) {
            return bubbleImage.substring(iLastIndexOf + 1);
        }
        return null;
    }

    public static String getMessageTitle(MsgItem msgItem) {
        if (msgItem == null) {
            return "";
        }
        if (isGameShare(msgItem)) {
            if (MsgItem.isSupportGameShare()) {
                MessageExtra messageExtra = msgItem.getMessageExtra();
                if (messageExtra != null) {
                    return messageExtra.getTitle();
                }
            } else {
                return LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT);
            }
        }
        return msgItem.msg;
    }

    public static Spannable getMessageTitleSpan(MsgItem msgItem, boolean z) {
        if (msgItem == null) {
            return new SpannableString("");
        }
        if (isGameShare(msgItem)) {
            if (MsgItem.isSupportGameShare()) {
                MessageExtra messageExtra = msgItem.getMessageExtra();
                if (messageExtra != null) {
                    return messageExtra.getTitleSpan(z);
                }
            } else {
                return new SpannableString("");
            }
        }
        return new SpannableString(msgItem.msg);
    }

    public static String getMessageContent(MsgItem msgItem) {
        if (msgItem == null) {
            return "";
        }
        if (isCommonMessage(msgItem)) {
            if (MsgItem.isSupportCommonMsg()) {
                MessageExtra messageExtra = msgItem.getMessageExtra();
                if (messageExtra != null) {
                    return messageExtra.getContent();
                }
            } else {
                return LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT);
            }
        } else if (isGameShare(msgItem)) {
            if (MsgItem.isSupportGameShare()) {
                MessageExtra messageExtra2 = msgItem.getMessageExtra();
                if (messageExtra2 != null) {
                    return messageExtra2.getContent();
                }
            } else {
                return LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT);
            }
        }
        return msgItem.msg;
    }

    public static Spannable getMessageSpan(MsgItem msgItem) {
        if (msgItem == null) {
            return new SpannableString("");
        }
        if (isCommonMessage(msgItem)) {
            if (MsgItem.isSupportCommonMsg()) {
                MessageExtra messageExtra = msgItem.getMessageExtra();
                if (messageExtra != null) {
                    return messageExtra.getContentSpan();
                }
            } else {
                return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT));
            }
        } else if (isGameShare(msgItem)) {
            if (MsgItem.isSupportGameShare()) {
                MessageExtra messageExtra2 = msgItem.getMessageExtra();
                if (messageExtra2 != null) {
                    return messageExtra2.getContentSpan();
                }
            } else {
                return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT));
            }
        }
        return new SpannableString(msgItem.msg);
    }

    public static boolean isSupportExpire(MsgItem msgItem) {
        MessageExtra messageExtra;
        if (msgItem != null && isGameShare(msgItem) && MsgItem.isSupportGameShare() && (messageExtra = msgItem.getMessageExtra()) != null) {
            return messageExtra.isSupportExpire();
        }
        return false;
    }

    public static Spannable getExpireTip(MsgItem msgItem) {
        MessageExtra messageExtra;
        if (msgItem == null) {
            return new SpannableString("");
        }
        if (isGameShare(msgItem) && MsgItem.isSupportGameShare() && (messageExtra = msgItem.getMessageExtra()) != null) {
            return messageExtra.getExpireSpan();
        }
        return new SpannableString("");
    }

    public static int getExpireDuration(MsgItem msgItem) {
        MessageExtra messageExtra;
        if (msgItem != null && isGameShare(msgItem) && MsgItem.isSupportGameShare() && (messageExtra = msgItem.getMessageExtra()) != null) {
            return messageExtra.getExpireDuration();
        }
        return 0;
    }

    public static void sendCommonMessage(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null");
            }
            SDKLog.d(TAG, "sendCommonMessage json:" + str);
            CommonMessage commonMessage = CommonMessage.parse(str);
            if (commonMessage == null) {
                throw new IllegalArgumentException("Common message parse json failed!");
            }
            if (commonMessage.getChannelType() == 100) {
                sendCountryMessage(commonMessage);
                sendAllianceMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 0) {
                sendCountryMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 1) {
                sendAllianceMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 2) {
                sendUserMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 3) {
                sendGroupMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 15) {
                sendWorldChampionShipMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 1000) {
                sendSaCampMessage(commonMessage);
                return;
            }
            if (commonMessage.getChannelType() == 1001) {
                sendSectForceMessage(commonMessage);
            } else if (commonMessage.getChannelType() == 1002) {
                sendBattleMessage(commonMessage);
            } else if (commonMessage.getChannelType() == 1003) {
                sendBattleCampMessage(commonMessage);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "sendCommonMessage err:", e);
        }
    }

    private static void sendSaCampMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 1000) {
            throw new UnsupportedOperationException("No contain sa camp type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("SaCampId is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", WebSocketManager.getSaCampId(), commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, (String) null);
    }

    private static void sendSectForceMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 1001) {
            throw new UnsupportedOperationException("No contain sect force type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("sectForceId is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", WebSocketManager.getSectForceId(), commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, (String) null);
    }

    private static void sendBattleMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 1002) {
            throw new UnsupportedOperationException("No contain Battle type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("BattleId is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        String battleRoomId = WebSocketManager.getBattleRoomId();
        if (TextUtils.isEmpty(battleRoomId)) {
            Log.d(TAG, "sendBattleMessage error: battleRoom id is empty");
        } else {
            WebSocketManager.getInstance().sendMessageCommand("chat.room", battleRoomId, commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, WebSocketManager.GROUP_BATTLE_CHAT);
        }
    }

    private static void sendBattleCampMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 1003) {
            throw new UnsupportedOperationException("No contain Battle Camp type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("BattleCampId is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", WebSocketManager.getBattleCampRoomId(), commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, WebSocketManager.GROUP_BATTLE_CHAT_CAMP);
    }

    private static void sendCountryMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 0 && commonMessage.getChannelType() != 100) {
            throw new UnsupportedOperationException("No contain country type!");
        }
        ChatChannel countryChannel = ChannelManager.getInstance().getCountryChannel();
        if (countryChannel == null) {
            throw new IllegalArgumentException("Country channel is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", countryChannel.channelType, commonMessage.getContent(), commonMessage.getPost(), TimeManager.getInstance().getCurrentTime(), json);
    }

    private static void sendAllianceMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 1 && commonMessage.getChannelType() != 100) {
            throw new UnsupportedOperationException("No contain alliance type!");
        }
        ChatChannel allianceChannel = ChannelManager.getInstance().getAllianceChannel();
        if (allianceChannel == null) {
            SDKLog.d(TAG, "Not has alliance channel!");
            return;
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", allianceChannel.channelType, commonMessage.getContent(), commonMessage.getPost(), TimeManager.getInstance().getCurrentTime(), json);
    }

    private static void sendUserMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 2) {
            throw new UnsupportedOperationException("No contain user type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("User id is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.user", commonMessage.getChannelId(), commonMessage.getContent(), commonMessage.getPost(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json);
    }

    public static void sendGroupMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 3) {
            throw new UnsupportedOperationException("No contain group type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("Group id is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", commonMessage.getChannelId(), commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, (String) null);
    }

    public static void sendWorldChampionShipMessage(CommonMessage commonMessage) throws Exception {
        if (commonMessage.getChannelType() != 15) {
            throw new UnsupportedOperationException("No contain world champion ship type!");
        }
        if (TextUtils.isEmpty(commonMessage.getChannelId())) {
            throw new IllegalArgumentException("WorldChampionShip id is null");
        }
        JSONObject json = commonMessage.getExtra().toJson();
        json.putOpt("userLang", ConfigManager.getInstance().gameLang);
        SDKLog.d(TAG, "sendCommonMessage extra:" + json);
        WebSocketManager.getInstance().sendMessageCommand("chat.room", WebSocketManager.getGameTeamRoomId(), commonMessage.getContent(), MessageUtils.getMessageType(commonMessage.getPost()), TimeManager.getInstance().getCurrentTime(), json, (String) null, (String) null);
    }
}
