package com.elex.chatservice.util;

import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class CrossServiceChatHelper {
    private static final String CROSS_SERVICE_GROUP_FILE = "cross_service_group_file";
    private static final String CROSS_SERVICE_GROUP_ID_SUFFIX = "apply_%s_%s_%s";
    private static final String CROSS_SERVICE_GROUP_SUFFIX = "apply_";
    private static final String TAG = "CrossServiceChatHelper";

    public static boolean hasMemberAttribute(String str) {
        try {
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            if (!TextUtils.isEmpty(currentUserId) && !TextUtils.isEmpty(str)) {
                return ChatServiceController.hostActivity.getSharedPreferences(CROSS_SERVICE_GROUP_FILE, 0).getBoolean(geCrossServiceGroupKey(currentUserId, str), false);
            }
            return false;
        } catch (Exception e) {
            Log.e(TAG, "hasSendMemberAttribute", e);
            return false;
        }
    }

    public static void setMemberAttribute(String str, boolean z) {
        try {
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            if (!TextUtils.isEmpty(currentUserId) && !TextUtils.isEmpty(str)) {
                SharedPreferences sharedPreferences = ChatServiceController.hostActivity.getSharedPreferences(CROSS_SERVICE_GROUP_FILE, 0);
                sharedPreferences.edit().putBoolean(geCrossServiceGroupKey(currentUserId, str), z).apply();
            }
        } catch (Exception e) {
            Log.e(TAG, "setSendMemberAttribute", e);
        }
    }

    private static String geCrossServiceGroupKey(String str, String str2) {
        return str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + str2;
    }

    public static String getCrossServiceGroupId(String str, String str2) {
        return String.format(CROSS_SERVICE_GROUP_ID_SUFFIX, WebSocketManager.getAppId(), str2, str);
    }

    public static String getCrossServiceGroupName(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return "";
        }
        return getCreatorName(chatChannel) + LanguageManager.getLangByKey(LanguageKeys.JOIN_CROSS_SERVICE_GROUP);
    }

    public static String getCrossServiceGroupName(UserInfo userInfo) {
        return getCreatorName(userInfo) + LanguageManager.getLangByKey(LanguageKeys.JOIN_CROSS_SERVICE_GROUP);
    }

    public static String getCrossServiceAttributeTitle(UserInfo userInfo) {
        String str;
        if (userInfo == null) {
            return "";
        }
        if (userInfo.serverId > 0) {
            str = userInfo.serverId + "";
        } else {
            str = "0";
        }
        return LanguageManager.getLangByKey(LanguageKeys.CROSSER_SERVICE_ATTRIBUTE, str, UserManager.getInstance().getNameStr(userInfo.uid));
    }

    public static String getCreatorName(ChatChannel chatChannel) {
        UserInfo user;
        String crossServiceCreator = getCrossServiceCreator(chatChannel);
        return (TextUtils.isEmpty(crossServiceCreator) || (user = UserManager.getInstance().getUser(crossServiceCreator)) == null) ? "" : getCreatorName(user);
    }

    public static String getCreatorName(UserInfo userInfo) {
        String str;
        if (userInfo == null) {
            return "";
        }
        if (userInfo.serverId > 0) {
            str = userInfo.serverId + "";
        } else {
            str = "0";
        }
        return LanguageManager.getLangByKey(LanguageKeys.CROSSER_SERVICE_ID, str, UserManager.getInstance().getNameStr(userInfo.uid));
    }

    public static boolean isCrossServiceGroup(int i) {
        return isSupport() && i == 11;
    }

    public static boolean isCrossServiceGroup(ChatChannel chatChannel) {
        if (!isSupport() || chatChannel == null) {
            return false;
        }
        return isCrossServiceGroup(chatChannel.channelType);
    }

    public static boolean isCrossServiceGroup(String str) {
        return !TextUtils.isEmpty(str) && isSupport() && str.startsWith(CROSS_SERVICE_GROUP_SUFFIX);
    }

    public static String getAllianceId(ChatChannel chatChannel) {
        int iLastIndexOf;
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID) || (iLastIndexOf = chatChannel.channelID.lastIndexOf(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR)) == -1 || iLastIndexOf >= chatChannel.channelID.length() - 1) {
            return "";
        }
        return chatChannel.channelID.substring(iLastIndexOf + 1);
    }

    public static String getCrossServiceCreator(ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.channelType != 11) {
            return null;
        }
        if (!TextUtils.isEmpty(chatChannel.roomOwner)) {
            return chatChannel.roomOwner;
        }
        return getCrossServiceCreator(chatChannel.channelID);
    }

    public static String getCrossServiceCreator(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        try {
            int length = getCrossServiceGroupSuffix().length();
            int i = length + 1;
            int iLastIndexOf = str.lastIndexOf(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            if (iLastIndexOf < length + 2) {
                return null;
            }
            return str.substring(i, iLastIndexOf);
        } catch (Exception e) {
            Log.e(TAG, "getCrossServiceCreator", e);
            return null;
        }
    }

    private static String getCrossServiceGroupSuffix() {
        return CROSS_SERVICE_GROUP_SUFFIX + WebSocketManager.getAppId();
    }

    public static StringBuffer getMemberAttribute(MsgItem msgItem) {
        return getMemberAttribute(msgItem, -1);
    }

    public static StringBuffer getMemberAttribute(MsgItem msgItem, int i) {
        if (msgItem == null) {
            return new StringBuffer();
        }
        return getAttribute(msgItem.attachmentId, i);
    }

    private static StringBuffer getAttribute(String str, int i) {
        int length;
        StringBuffer stringBuffer = new StringBuffer();
        try {
            JSONObject jSONObject = new JSONObject(str);
            if (!jSONObject.has("data")) {
                return stringBuffer;
            }
            JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("data");
            if (jSONArrayOptJSONArray == null) {
                jSONArrayOptJSONArray = new JSONArray(jSONObject.getString("data"));
            }
            if (i > 0) {
                length = Math.min(i, jSONArrayOptJSONArray.length());
            } else {
                length = jSONArrayOptJSONArray.length();
            }
            for (int i2 = 0; i2 < length; i2++) {
                JSONObject jSONObjectOptJSONObject = jSONArrayOptJSONArray.optJSONObject(i2);
                if (jSONObjectOptJSONObject != null) {
                    String strOptString = jSONObjectOptJSONObject.optString("dialog");
                    String strOptString2 = jSONObjectOptJSONObject.optString("value");
                    if (strOptString != null && strOptString2 != null) {
                        stringBuffer.append(LanguageManager.getLangByKey(strOptString));
                        stringBuffer.append(": ").append(strOptString2);
                        if (i2 != length - 1) {
                            stringBuffer.append("\n");
                        }
                    }
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "getAttribute", e);
        }
        return stringBuffer;
    }

    public static boolean isSupport() {
        return SwitchManager.isEnable(Constant.CROSS_SERVICE_CHAT);
    }
}
