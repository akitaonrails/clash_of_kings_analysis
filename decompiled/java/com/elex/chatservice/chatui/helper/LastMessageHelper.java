package com.elex.chatservice.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class LastMessageHelper {
    private static final String TAG = "LastMessageHelper";

    private static boolean isNull(Object obj) {
        return obj == null;
    }

    public static MsgItem getCustomLastMessage() {
        try {
            List<ChatChannel> customChannelList = getCustomChannelList();
            ArrayList arrayList = new ArrayList(customChannelList.size());
            Iterator<ChatChannel> it = customChannelList.iterator();
            while (it.hasNext()) {
                MsgItem lastMessage = getLastMessage(it.next());
                if (lastMessage != null) {
                    arrayList.add(lastMessage);
                }
            }
            sortMessage(arrayList);
            return (MsgItem) getLastMessage(arrayList);
        } catch (Exception e) {
            SDKLog.e(TAG, "getCustomLastMessage err:", e);
            return null;
        }
    }

    private static List<ChatChannel> getCustomChannelList() {
        ArrayList<ChatChannel> arrayList = new ArrayList();
        arrayList.add(ChannelManager.getInstance().getCountrySysChannel());
        if (hasAllianceConversation()) {
            arrayList.add(ChannelManager.getInstance().getAllianceSysChannel());
        }
        arrayList.addAll(ChannelManager.getInstance().getAllMsgChannelById("message"));
        arrayList.addAll(ChannelManager.getInstance().getAllMsgChannelById(MailManager.CHANNELID_MOD));
        for (ChatChannel chatChannel : arrayList) {
            if (chatChannel != null && !chatChannel.hasInitLoaded()) {
                chatChannel.loadMoreMsg();
            }
        }
        return arrayList;
    }

    public static MsgItem getLastMessage(ChatChannel chatChannel) {
        return getLastMessage(chatChannel, true);
    }

    public static MsgItem getLastMessage(ChatChannel chatChannel, boolean z) {
        ArrayList arrayList = new ArrayList();
        if (chatChannel != null) {
            if (z) {
                try {
                    if (BlockHelper.isBlock(chatChannel)) {
                    }
                } catch (Exception e) {
                    SDKLog.e(TAG, "getMessages err:" + e);
                }
            }
            List<MsgItem> sendMessage = getSendMessage(chatChannel);
            if (chatChannel.msgList != null) {
                for (MsgItem msgItem : chatChannel.msgList) {
                    if (msgItem != null && !TextUtils.isEmpty(msgItem.msg) && (SwitchManager.isEnable(Constant.CHAT_SHOW_EXPIRED_MESSAGE) || !msgItem.isExpire())) {
                        arrayList.add(msgItem);
                        removeHasSendMessage(sendMessage, msgItem);
                    }
                }
            }
            ArrayList arrayList2 = new ArrayList(sendMessage.size());
            for (MsgItem msgItem2 : sendMessage) {
                if (msgItem2 != null && !TextUtils.isEmpty(msgItem2.msg)) {
                    arrayList2.add(msgItem2);
                }
            }
            arrayList.addAll(arrayList2);
            sortMessage(arrayList);
            return (MsgItem) getLastMessage(arrayList);
        }
        return null;
    }

    private static <E> E getLastMessage(List<E> list) {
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

    private static void sortMessage(List<MsgItem> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        Collections.sort(list, new Comparator<MsgItem>() { // from class: com.elex.chatservice.chatui.helper.LastMessageHelper.1
            @Override // java.util.Comparator
            public int compare(MsgItem msgItem, MsgItem msgItem2) {
                if (msgItem == null) {
                    return msgItem2 == null ? 0 : -1;
                }
                if (msgItem2 != null && LastMessageHelper.getTime(msgItem) <= LastMessageHelper.getTime(msgItem2)) {
                    return LastMessageHelper.getTime(msgItem) == LastMessageHelper.getTime(msgItem2) ? 0 : -1;
                }
                return 1;
            }
        });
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
                    if (msgItem != null && !TextUtils.isEmpty(msgItem.msg)) {
                        arrayList.add(msgItem);
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "getSendMessage err:" + e);
        }
        return arrayList;
    }

    private static boolean hasAllianceConversation() {
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        return (currentUser == null || TextUtils.isEmpty(currentUser.allianceId)) ? false : true;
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

    /* JADX INFO: Access modifiers changed from: private */
    public static long getTime(MsgItem msgItem) {
        int i;
        if (msgItem.createTime > 0) {
            i = msgItem.createTime;
        } else {
            i = msgItem.sendLocalTime;
        }
        return i;
    }
}
