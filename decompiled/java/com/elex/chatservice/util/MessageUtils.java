package com.elex.chatservice.util;

import android.text.TextUtils;
import com.elex.chatservice.chat.knight.KnightTeamHelper;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.timeline.view.fragment.TimelineFragment;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class MessageUtils {
    public static int getMessageType(int i) {
        if (i == 0 || i == 6) {
            return 0;
        }
        return i != 15 ? 1 : 2;
    }

    public static String getMessageRoomId(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return "";
        }
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            return chatChannel.channelID;
        }
        if (chatChannel.channelType == 14) {
            return KnightTeamHelper.getKnightTeamRoomId(chatChannel.channelID);
        }
        return getMessageRoomId(chatChannel.channelType);
    }

    public static String getMessageRoomId(int i) {
        if (i == 0 || i == 10) {
            return WebSocketManager.getCountryRoomId();
        }
        if (i == 1 || i == 8) {
            return WebSocketManager.getAllianceRoomId();
        }
        if (i == 7) {
            return WebSocketManager.getBattleFieldRoomId();
        }
        if (i == 12) {
            return WebSocketManager.globalRandomRoomId;
        }
        if (i == 13) {
            return WebSocketManager.localRandomRoomId;
        }
        if (i == 15) {
            return WebSocketManager.getGameTeamRoomId();
        }
        if (i == 1000) {
            return WebSocketManager.getSaCampId();
        }
        if (i == 1001) {
            return WebSocketManager.getSectForceId();
        }
        if (i == 1002) {
            return WebSocketManager.getBattleRoomId();
        }
        if (i != 1003) {
            return "";
        }
        return WebSocketManager.getBattleCampRoomId();
    }

    public static JSONObject getMessageExtra(int i, int i2, String str, String str2, String[] strArr) {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("post", i2);
            if (!TextUtils.isEmpty(str)) {
                if (22 == i2) {
                    jSONObject.put("shareExtra", new JSONObject(str));
                } else {
                    jSONObject.put("media", str);
                }
            }
            if (isSupportAtMessage(i, i2) && !TextUtils.isEmpty(str2)) {
                jSONObject.put("atUids", str2);
            }
            if (isSupportLimit(i)) {
                jSONObject.put("limit", SwitchManager.isEnable(Constant.ECG_CHAT_SHOW_CHAT_OPT_LIMIT) ? 2 : 1);
            }
            if (ChatServiceController.newLastUpdateTime > 0) {
                jSONObject.put(TimelineFragment.SORT_TYPE_HOT, ((long) ChatServiceController.newLastUpdateTime) * 1000);
            }
            if (14 == i && strArr != null) {
                JSONArray jSONArray = new JSONArray();
                for (String str3 : strArr) {
                    jSONArray.put(str3);
                }
                jSONObject.put("receiveUserArray", jSONArray);
            }
            jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        return jSONObject;
    }

    public static String getMessageExtraRoomId(int i) {
        if (i == 7 && ChatServiceController.kingdomBattleEnemyServerId != -1 && !ChatServiceController.canEnterDragonObserverRoom() && ChatServiceController.getInstance().isInKingdomBattleField()) {
            return WebSocketManager.getRoomIdPrefix() + "country_" + ChatServiceController.kingdomBattleEnemyServerId;
        }
        return "";
    }

    public static String getMessageGroup(int i) {
        if (i == 7) {
            return WebSocketManager.getBattleFieldGroup();
        }
        if (i == 1002) {
            return WebSocketManager.GROUP_BATTLE_CHAT;
        }
        if (i == 1003) {
            return WebSocketManager.GROUP_BATTLE_CHAT_CAMP;
        }
        return "";
    }

    private static boolean isSupportLimit(int i) {
        return ECGUtils.formatMessageEnable() && (i == 0 || i == 7);
    }

    private static boolean isSupportAtMessage(int i, int i2) {
        return isSupportAtMessage(i) && i2 != 15;
    }

    public static boolean isSupportAtMessage(int i) {
        return i == 0 || 1 == i || 3 == i || ChannelUtils.isRandomChat(i) || 11 == i || 1000 == i || 1001 == i || 1002 == i || 1003 == i;
    }
}
