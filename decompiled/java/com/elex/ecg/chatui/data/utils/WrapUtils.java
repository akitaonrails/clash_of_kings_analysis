package com.elex.ecg.chatui.data.utils;

import android.text.TextUtils;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.GlobalConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.LocalConversation;

/* JADX INFO: loaded from: classes3.dex */
public class WrapUtils {
    public static boolean isGroupChat(int i) {
        return i == 3 || i == 11;
    }

    public static boolean isMultiChat(int i) {
        return i == 0 || i == 7 || i == 1 || i == 8 || i == 3 || i == 10;
    }

    public static String wrapConversationId(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return null;
        }
        int iWrapConversationType = ConversationType.wrapConversationType(chatChannel);
        if (iWrapConversationType == 0) {
            return BaseConversation.ID_SYSTEM;
        }
        if (iWrapConversationType == 5) {
            return BaseConversation.ID_LOCAL;
        }
        if (iWrapConversationType == 6) {
            return BaseConversation.ID_GLOBAL;
        }
        return chatChannel.channelID;
    }

    public static String wrapConversationId(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        return DBDefinition.CHANNEL_ID_PREFIX_STANDALONG + str;
    }

    public static String wrapGroupId(String str) {
        if (TextUtils.isEmpty(str)) {
            return str;
        }
        if (str.equals(GlobalConversation.getConversationId())) {
            return BaseConversation.ID_GLOBAL;
        }
        return str.equals(LocalConversation.getConversationId()) ? BaseConversation.ID_LOCAL : str;
    }

    public static String wrapChannelId(String str) {
        if (BaseConversation.ID_GLOBAL.equals(str)) {
            return GlobalConversation.getConversationId();
        }
        return BaseConversation.ID_LOCAL.equals(str) ? LocalConversation.getConversationId() : str;
    }

    public static boolean isSingleChat(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return false;
        }
        return isSingleChat(chatChannel.channelType);
    }

    public static boolean isSingleChat(int i) {
        return !isMultiChat(i);
    }

    public static boolean isGroupChat(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return false;
        }
        return isGroupChat(chatChannel.channelType);
    }
}
