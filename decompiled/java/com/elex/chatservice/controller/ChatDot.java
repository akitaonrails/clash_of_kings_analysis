package com.elex.chatservice.controller;

import android.text.TextUtils;
import android.util.Base64;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.RoomResponseCommand;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.net.WebSocketManager;
import java.net.URI;
import java.util.HashMap;
import java.util.Map;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ChatDot {
    public static final String CHAT_CRASH_LOG = "ECGAndroidAnayCrashLog";
    public static final String CHAT_DNS = "ECGDNSRequestFail";
    public static final String CHAT_LAUNCH_GROUP = "ECGLaunchGroupChat";
    public static final String CHAT_SEND_MESSAGE = "ECGLogSendFirstMessageTime";
    public static final String CHAT_WEBSOCKET_CONNET = "ECGLogFirstSocketConnectTime";
    private static final String LOG_COST_TIME = "ECGLogCostTime";
    public static final String MESSAGE_SEND_FAIL = "ECGSendMessageFail";
    public static final String METHOD_GLOBAL_CONFIG = "globalConfig";
    public static final String METHOD_SWITCH = "switch";
    private static String TAG = "ChatDot";
    private static final int TYPE_DEFAULT = 0;
    private static final int TYPE_READED = 2;
    private static final int TYPE_RECEIVE = 1;
    private static final int TYPE_REPLAY = 3;
    private static Map<String, Long> sHashMap = new HashMap();
    private static long sTime;

    public static void dotMethodCostTime(String str, long j) {
        sHashMap.put(str, Long.valueOf(System.currentTimeMillis() - j));
    }

    public static void initTimeDot() {
        try {
            if (SwitchManager.isDisable(Constant.LOG_INIT_COST_TIME)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            for (Map.Entry<String, Long> entry : sHashMap.entrySet()) {
                if (!TextUtils.isEmpty(entry.getKey()) && entry.getValue() != null && entry.getValue().longValue() >= 0) {
                    jSONObject.put(entry.getKey(), entry.getValue());
                } else {
                    SDKLog.e(TAG, "Init time key or value is null, ignore!");
                }
            }
            String string = jSONObject.toString();
            SDKLog.d(TAG, "Init time dot result:" + string);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{LOG_COST_TIME, string});
        } catch (Exception e) {
            SDKLog.e(TAG, "Init time dot error:", e);
        }
    }

    public static void clearTime() {
        sHashMap.clear();
    }

    public static void modMessageDot(MsgItem[] msgItemArr, ChatTable chatTable) {
        if (chatTable == null) {
            return;
        }
        modMessageDot(msgItemArr, chatTable.channelID);
    }

    public static void modMessageDot(MsgItem[] msgItemArr, String str) {
        try {
            if (isSupportModDot(str)) {
                if (msgItemArr == null || TextUtils.isEmpty(str)) {
                    throw new NullPointerException("Msg item or channelID is null!!!");
                }
                JSONArray jSONArray = new JSONArray();
                for (MsgItem msgItem : msgItemArr) {
                    if (isModMessage(msgItem)) {
                        String str2 = msgItem.uid;
                        String toUid = getToUid(str, str2);
                        String str3 = msgItem.msg;
                        int i = msgItem.createTime > 0 ? msgItem.createTime : msgItem.sendLocalTime;
                        int type = getType(msgItem);
                        JSONObject jSONObject = new JSONObject();
                        jSONObject.put("fromUid", str2);
                        jSONObject.put("toUid", toUid);
                        jSONObject.put("type", String.valueOf(type));
                        jSONObject.put(RtspHeaders.Values.TIME, String.valueOf(i));
                        jSONObject.put("content", str3);
                        jSONArray.put(jSONObject);
                    }
                }
                if (jSONArray.length() == 0) {
                    SDKLog.d(TAG, "Message dot jsonArray is null!!!");
                    return;
                }
                String string = jSONArray.toString();
                if (TextUtils.isEmpty(string)) {
                    return;
                }
                SDKLog.d(TAG, "Message dot msg json:" + string);
                JniController.getInstance().excuteJNIVoidMethod("setModdatatoserverfornew", new Object[]{string});
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "Message dot msg error:", e);
        }
    }

    public static void modMessageDot(ChatChannel chatChannel) {
        try {
            if (chatChannel == null) {
                throw new NullPointerException("ChatChannel is null!!!");
            }
            if (isSupportModDot(chatChannel.channelID)) {
                String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                String currentUserId = UserManager.getInstance().getCurrentUserId();
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("fromUid", actualUidFromChannelId);
                jSONObject.put("toUid", currentUserId);
                jSONObject.put("type", String.valueOf(2));
                jSONObject.put(RtspHeaders.Values.TIME, TimeManager.getInstance().getCurrentTime());
                jSONObject.put("content", "");
                jSONArray.put(jSONObject);
                String string = jSONArray.toString();
                if (TextUtils.isEmpty(string)) {
                    return;
                }
                SDKLog.d(TAG, "Message dot json:" + string);
                JniController.getInstance().excuteJNIVoidMethod("setModdatatoserverfornew", new Object[]{string});
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "Message dot error:", e);
        }
    }

    public static void userLanguageEmpty(JSONObject jSONObject) {
        if (jSONObject == null) {
            return;
        }
        try {
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{"ECGGameLanguageEmpty", jSONObject.toString()});
        } catch (Exception e) {
            SDKLog.e(TAG, "Message dot error:", e);
        }
    }

    public static void sendMessageError(MsgItem msgItem, int i, String str, String str2, JSONObject jSONObject, String str3) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_SEND_MESSAGE_FAILD)) {
                return;
            }
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("roomId", str2);
            if (jSONObject != null) {
                jSONObject2.put("ExtraDic", jSONObject);
            }
            jSONObject2.put("post", msgItem.post);
            jSONObject2.put("sendLocalTime", msgItem.sendLocalTime);
            jSONObject2.put("msgContent", msgItem.msg);
            jSONObject2.put("uid", msgItem.uid);
            jSONObject2.put("channelId", str);
            jSONObject2.put("channelType", i);
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("msg", jSONObject2);
            jSONObject3.put("socketStatus", WebSocketManager.getInstance().getState());
            jSONObject3.put("error", str3);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{MESSAGE_SEND_FAIL, jSONObject3.toString()});
        } catch (Exception e) {
            SDKLog.e(TAG, "Message send dot error:", e);
        }
    }

    public static void chatDotSwitch(int i) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", CHAT_DNS);
            jSONObject.put("type", METHOD_SWITCH);
            jSONObject.put(AuthorizationResponseParser.CODE, i);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_DNS, jSONObject.toString()});
        } catch (Exception e) {
            SDKLog.e(TAG, "chatDotSwitch err:", e);
        }
    }

    public static void chatDotGlobalConfig(int i) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", CHAT_DNS);
            jSONObject.put("type", METHOD_GLOBAL_CONFIG);
            jSONObject.put(AuthorizationResponseParser.CODE, i);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_DNS, jSONObject.toString()});
        } catch (Exception e) {
            SDKLog.e(TAG, "chatDotGlobalConfig err:", e);
        }
    }

    public static void chatDotWebsocket(URI uri, long j, String str) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_LOG_WEBSOCKET_CONNECT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", CHAT_WEBSOCKET_CONNET);
            jSONObject.put("socketUrl", uri.toString());
            jSONObject.put("costTime", j);
            if (str != null) {
                jSONObject.put("error", String.valueOf(Base64.encode(str.getBytes("utf-8"), 0)));
            }
            String string = jSONObject.toString();
            SDKLog.d(TAG, "chatDotWebsocket:" + string);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_WEBSOCKET_CONNET, string});
        } catch (Exception e) {
            SDKLog.e(TAG, "chatDotWebsocket err:", e);
        }
    }

    public static void chatDotSendMessage(long j, String str, String str2) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_LOG_SEND_MESSAGE)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", CHAT_SEND_MESSAGE);
            jSONObject.put("costTime", j);
            jSONObject.put("roomId", str);
            if (str2 != null) {
                jSONObject.put("errorCode", str2);
            }
            String string = jSONObject.toString();
            SDKLog.d(TAG, "chatDotSendMessage:" + string);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_SEND_MESSAGE, string});
        } catch (Exception e) {
            SDKLog.e(TAG, "chatDotSendMessage err:", e);
        }
    }

    public static void dotCrashLog(String str, String str2, Throwable th) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_LOG_DOT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", CHAT_CRASH_LOG);
            jSONObject.put("logTag", str);
            if (str2 != null) {
                jSONObject.put("message", str2);
            }
            if (th != null) {
                jSONObject.put("error", th.getMessage());
            }
            String string = jSONObject.toString();
            SDKLog.d(TAG, "dotCrash:" + string);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_CRASH_LOG, string});
        } catch (Exception e) {
            SDKLog.e(TAG, "chatDotSendMessage err:", e);
        }
    }

    public static void dotGroupChatStart() {
        sTime = System.currentTimeMillis();
    }

    public static void dotGroupChat(RoomResponseCommand roomResponseCommand) {
        try {
            if (!SwitchManager.isDisable(Constant.CHAT_LAUNCH_GROUP_CHAT_DOT) && roomResponseCommand != null && roomResponseCommand.roomInfo != null) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("event", CHAT_LAUNCH_GROUP);
                jSONObject.put("id", roomResponseCommand.roomInfo.id);
                jSONObject.put("founder", roomResponseCommand.roomInfo.founder);
                jSONObject.put("name", roomResponseCommand.roomInfo.name);
                jSONObject.put(DBDefinition.CHANNEL_CREATE_SCENCES, roomResponseCommand.roomInfo.createScenes);
                jSONObject.put("members", roomResponseCommand.roomInfo.members);
                jSONObject.put("costTime", System.currentTimeMillis() - sTime);
                String string = jSONObject.toString();
                SDKLog.d(TAG, "dotGroupChat:" + string);
                JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{CHAT_LAUNCH_GROUP, string});
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "dotGroupChat err:", e);
        }
    }

    private static boolean isSupportModDot(String str) {
        return !SwitchUtils.modDataToServiceEnable && !TextUtils.isEmpty(str) && str.contains("standalone") && str.contains(MailManager.CHANNELID_MOD);
    }

    private static int getType(MsgItem msgItem) {
        if (msgItem == null || TextUtils.isEmpty(msgItem.uid)) {
            return 0;
        }
        String str = UserManager.getInstance().getCurrentUser().uid;
        if (TextUtils.isEmpty(str)) {
            return 0;
        }
        return str.equals(msgItem.uid) ? msgItem.readStatus == 0 ? 3 : 0 : msgItem.readStatus == 0 ? 1 : 2;
    }

    private static String getToUid(String str, String str2) {
        try {
            if (!TextUtils.isEmpty(str) && !TextUtils.isEmpty(str2)) {
                String currentUserId = UserManager.getInstance().getCurrentUserId();
                if (TextUtils.isEmpty(currentUserId)) {
                    return null;
                }
                return !str2.equals(currentUserId) ? currentUserId : ChannelManager.getInstance().getActualUidFromChannelId(str);
            }
        } catch (Exception unused) {
        }
        return null;
    }

    private static boolean isModMessage(MsgItem msgItem) {
        return msgItem != null && (msgItem.post == 200 || msgItem.post == 201);
    }
}
