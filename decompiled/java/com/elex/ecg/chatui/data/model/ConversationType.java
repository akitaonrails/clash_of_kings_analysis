package com.elex.ecg.chatui.data.model;

import android.text.TextUtils;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;

/* JADX INFO: loaded from: classes3.dex */
public final class ConversationType {
    public static final int TYPE_ALLIANCE = 2;
    public static final int TYPE_BATTLE = 8;
    public static final int TYPE_BATTLE_CHAT_CAMP_TEAM = 1003;
    public static final int TYPE_BATTLE_CHAT_TEAM = 1002;
    public static final int TYPE_COUNTRY = 1;
    public static final int TYPE_CROSS_GROUP = 7;
    public static final int TYPE_DEFAULT = -1;
    public static final int TYPE_GLOBAL_GROUP = 6;
    public static final int TYPE_GROUP = 4;
    public static final int TYPE_KNIGHT_TEAM = 9;
    public static final int TYPE_LOCAL_GROUP = 5;
    public static final int TYPE_SA_CAMP_TEAM = 1000;
    public static final int TYPE_SECT_FORCE_TEAM = 1001;
    public static final int TYPE_SINGLE = 3;
    public static final int TYPE_SYSTEM = 0;
    public static final int TYPE_UI_CUSTOM = 999;
    public static final int TYPE_WORLD_CHAMPIONSHIP_TEAM = 10;

    public static int toChannelType(int i) {
        switch (i) {
            case 1:
                return 0;
            case 2:
                return 1;
            case 3:
                return 2;
            case 4:
                return 3;
            case 5:
                return 13;
            case 6:
                return 12;
            case 7:
                return 11;
            case 8:
                return 7;
            case 9:
                return 14;
            case 10:
                return 15;
            default:
                switch (i) {
                    case 999:
                        return 6;
                    case 1000:
                        return 1000;
                    case 1001:
                        return 1001;
                    case 1002:
                        return 1002;
                    case 1003:
                        return 1003;
                    default:
                        return -1;
                }
        }
    }

    public static int wrapConversationType(int i) {
        if (i == 0) {
            return 1;
        }
        if (i == 1) {
            return 2;
        }
        if (i == 2) {
            return 3;
        }
        if (i == 3) {
            return 4;
        }
        if (i == 6) {
            return 999;
        }
        if (i == 7) {
            return 8;
        }
        if (i == 8) {
            return 0;
        }
        switch (i) {
            case 10:
                return 0;
            case 11:
                return 7;
            case 12:
                return 6;
            case 13:
                return 5;
            case 14:
                return 9;
            case 15:
                return 10;
            default:
                switch (i) {
                    case 1000:
                        return 1000;
                    case 1001:
                        return 1001;
                    case 1002:
                        return 1002;
                    case 1003:
                        return 1003;
                    default:
                        return -1;
                }
        }
    }

    public static int wrapConversationType(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return 3;
        }
        if (ChannelUtils.isRandomChat(chatChannel.channelType) && !TextUtils.isEmpty(chatChannel.channelID)) {
            if (chatChannel.channelID.equals(WebSocketManager.globalRandomRoomId) && WebSocketManager.GROUP_RANDOM_GLOBAL.equals(WebSocketManager.globalRandomGroup)) {
                return 6;
            }
            if (chatChannel.channelID.equals(WebSocketManager.localRandomRoomId) && "local".equals(WebSocketManager.localRandomGroup)) {
                return 5;
            }
        }
        return wrapConversationType(chatChannel.channelType);
    }

    public static int toChannelType(String str, int i) {
        if (i == 0) {
            return BaseConversation.ID_SYSTEM_COUNTRY.equals(str) ? 10 : 8;
        }
        return toChannelType(i);
    }
}
