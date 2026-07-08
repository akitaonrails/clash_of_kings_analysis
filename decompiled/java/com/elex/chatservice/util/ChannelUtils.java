package com.elex.chatservice.util;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelUtils {
    private static final String TAG = "ChannelUtils";

    public static boolean isRandomChat(int i) {
        return i == 12 || i == 13;
    }

    public static List<ChatChannel> getAllMsgChannels(String str, boolean z) {
        List<ChatChannel> allMsgChannelById = ChannelManager.getInstance().getAllMsgChannelById(str);
        if (allMsgChannelById == null || allMsgChannelById.isEmpty()) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(allMsgChannelById.size());
        for (ChatChannel chatChannel : allMsgChannelById) {
            if (chatChannel != null) {
                if (z) {
                    if (isStrangerChannel(chatChannel)) {
                        arrayList.add(chatChannel);
                    }
                } else if (!isStrangerChannel(chatChannel)) {
                    arrayList.add(chatChannel);
                }
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId:" + str + ", size:" + arrayList.size());
        return arrayList;
    }

    public static List<ChatChannel> getAllUnreadMsgChannels(String str, boolean z) {
        List<ChatChannel> allMsgChannels = getAllMsgChannels(str, z);
        if (allMsgChannels == null || allMsgChannels.isEmpty()) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(allMsgChannels.size());
        for (ChatChannel chatChannel : allMsgChannels) {
            if (chatChannel != null && chatChannel.isUnread()) {
                arrayList.add(chatChannel);
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId:" + str + ", size:" + arrayList.size());
        return arrayList;
    }

    public static List<ChatChannel> getLoadedMsgChannels(String str, boolean z) {
        List<ChatChannel> loadedChannelListById = ChannelManager.getInstance().getLoadedChannelListById(str);
        if (loadedChannelListById == null || loadedChannelListById.isEmpty()) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(loadedChannelListById.size());
        for (ChatChannel chatChannel : loadedChannelListById) {
            if (chatChannel != null) {
                if (z) {
                    if (isStrangerChannel(chatChannel)) {
                        arrayList.add(chatChannel);
                    }
                } else if (!isStrangerChannel(chatChannel)) {
                    arrayList.add(chatChannel);
                }
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId:" + str + ", size:" + arrayList.size());
        return arrayList;
    }

    public static boolean isStrangerChannel(ChatChannel chatChannel) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return true;
        }
        if (chatChannel.channelType != 2) {
            return false;
        }
        if (UserManager.getInstance().containFriendMemberInMap(ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID))) {
            return false;
        }
        if (UserManager.getInstance().allianceMemberInfoMap == null) {
            return true;
        }
        return !UserManager.getInstance().allianceMemberInfoMap.containsKey(r4);
    }

    public static String getRecentContactListData(int i) {
        JSONObject userJson;
        if (i <= 0) {
            return "";
        }
        try {
            List<ChatChannel> recentChannelBySort = getRecentChannelBySort(i);
            JSONArray jSONArray = new JSONArray();
            for (ChatChannel chatChannel : recentChannelBySort) {
                if (chatChannel != null && !TextUtils.isEmpty(chatChannel.channelID)) {
                    String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                    if (!TextUtils.isEmpty(actualUidFromChannelId) && (userJson = getUserJson(actualUidFromChannelId)) != null) {
                        jSONArray.put(userJson);
                    }
                }
            }
            return jSONArray.toString();
        } catch (Exception e) {
            SDKLog.e(TAG, "getRecentContactListData err:", e);
            return "";
        }
    }

    private static List<ChatChannel> getRecentChannelBySort(int i) {
        List<ChatChannel> allMsgChannelById = ChannelManager.getInstance().getAllMsgChannelById("message");
        ArrayList arrayList = new ArrayList();
        if (allMsgChannelById != null && !allMsgChannelById.isEmpty()) {
            for (ChatChannel chatChannel : allMsgChannelById) {
                if (chatChannel != null && 2 == chatChannel.channelType) {
                    arrayList.add(chatChannel);
                }
            }
        }
        sortChannel(arrayList);
        return arrayList.size() > i ? arrayList.subList(0, i) : arrayList;
    }

    private static JSONObject getUserJson(String str) {
        try {
            UserInfo user = UserManager.getInstance().getUser(str);
            if (user == null) {
                return null;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("userId", str);
            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, UserManager.getInstance().getNameStr(str));
            jSONObject.put("headPicUrl", user.getHeadUrl());
            if (TextUtils.isEmpty(user.asn)) {
                jSONObject.put("allianceShortName", "");
            } else {
                jSONObject.put("allianceShortName", user.asn);
            }
            return jSONObject;
        } catch (Exception e) {
            SDKLog.e(TAG, "getUserJson err:", e);
            return null;
        }
    }

    public static void sortChannel(List<ChatChannel> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        Collections.sort(list, new Comparator<ChatChannel>() { // from class: com.elex.chatservice.util.ChannelUtils.1
            @Override // java.util.Comparator
            public int compare(ChatChannel chatChannel, ChatChannel chatChannel2) {
                if (chatChannel == null) {
                    return chatChannel2 == null ? 0 : 1;
                }
                if (chatChannel2 == null) {
                    return -1;
                }
                long lastMessageTime = ChannelUtils.getLastMessageTime(chatChannel);
                long lastMessageTime2 = ChannelUtils.getLastMessageTime(chatChannel2);
                if (lastMessageTime > lastMessageTime2) {
                    return -1;
                }
                return lastMessageTime == lastMessageTime2 ? 0 : 1;
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static long getLastMessageTime(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return -1L;
        }
        if (!TextUtils.isEmpty(chatChannel.draft)) {
            return chatChannel.draftTime;
        }
        long maxTime = getMaxTime(chatChannel.sendingMsgList);
        long maxTime2 = getMaxTime(chatChannel.msgList);
        return maxTime2 > maxTime ? maxTime2 : maxTime;
    }

    private static long getMaxTime(List<MsgItem> list) {
        int i;
        long j = -1;
        if (list != null && !list.isEmpty()) {
            for (MsgItem msgItem : list) {
                if (msgItem != null) {
                    if (msgItem.createTime > 0) {
                        if (msgItem.createTime > j) {
                            i = msgItem.createTime;
                            j = i * 1000;
                        }
                    } else if (msgItem.sendLocalTime > j) {
                        i = msgItem.sendLocalTime;
                        j = i * 1000;
                    }
                }
            }
        }
        return j;
    }
}
