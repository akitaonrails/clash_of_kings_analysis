package com.elex.chatservice.controller;

import android.app.Activity;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.RoomGroupCmd;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import java.util.HashMap;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class CrossServiceChatManager {
    private static final String TAG = "CrossServiceChatManager";
    private static volatile CrossServiceChatManager sInstance;
    private final HashMap<String, String> sAttributeCache = new HashMap<>();

    private CrossServiceChatManager() {
    }

    public static CrossServiceChatManager getInstance() {
        if (sInstance == null) {
            synchronized (CrossServiceChatManager.class) {
                if (sInstance == null) {
                    sInstance = new CrossServiceChatManager();
                }
            }
        }
        return sInstance;
    }

    public void createGroup(String str, String str2, String str3) {
        try {
            if (!CrossServiceChatHelper.isSupport()) {
                Log.d(TAG, "Cross service switch is disable");
                return;
            }
            if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
                throw new IllegalArgumentException("Alliance or member id is null!!!");
            }
            if (TextUtils.isEmpty(str3)) {
                throw new IllegalArgumentException("User attribute is null!!!");
            }
            UserInfo currentUser = UserManager.getInstance().getCurrentUser();
            if (currentUser == null || TextUtils.isEmpty(currentUser.uid)) {
                throw new IllegalArgumentException("Current user is null!!!");
            }
            Log.d(TAG, "createCrossServiceGroup allianceId:" + str + ", membersUid:" + str2 + ", attribute:" + str3);
            WebSocketManager.getInstance().sendCommand(RoomGroupCmd.ROOMGROUP_CREATE.cmd, "name", CrossServiceChatHelper.getCrossServiceGroupName(currentUser), "allianceId", str, "members", str2);
            this.sAttributeCache.put(CrossServiceChatHelper.getCrossServiceGroupId(str, currentUser.uid), str3);
        } catch (Exception e) {
            Log.e(TAG, "createCrossServiceGroup", e);
        }
    }

    public void joinGroup(String str, String str2) {
        try {
            if (!CrossServiceChatHelper.isSupport()) {
                Log.d(TAG, "Cross service switch is disable");
                return;
            }
            if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
                throw new IllegalArgumentException("Alliance or member id is null!!!");
            }
            Log.d(TAG, "joinCrossServiceGroup allianceId:" + str + ", memberUid:" + str2);
            WebSocketManager.getInstance().sendCommand(RoomGroupCmd.ROOMGROUP_INVITE.cmd, "roomId", CrossServiceChatHelper.getCrossServiceGroupId(str, str2), "members", UserManager.getInstance().getCurrentUserId());
        } catch (Exception e) {
            Log.e(TAG, "joinCrossServiceGroup", e);
        }
    }

    public static void showCrossServiceSetting(Activity activity, String str) {
        Log.d(TAG, "showCrossServiceSetting allianceId:" + str);
        try {
            if (CrossServiceChatHelper.isSupport()) {
                ECGNativeJniAdapter.showCrossServiceSetting(str);
                if (activity != null && !activity.isFinishing()) {
                    ChatServiceController.showGameActivity(activity);
                }
            } else {
                Log.d(TAG, "Cross service switch is disable");
            }
        } catch (Exception e) {
            Log.e(TAG, "showCrossServiceSetting", e);
        }
    }

    private void sendMemberAttributes(String str, String str2) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("data", str2);
            jSONObject.put("post", 106);
            WebSocketManager.getInstance().sendRoomMessage(str, "msg", TimeManager.getInstance().getCurrentTime(), jSONObject);
        } catch (Exception e) {
            Log.e(TAG, "sendMemberAttributes", e);
        }
    }

    public void onHandlerCreateSuccess(ChatChannel chatChannel) {
        Log.d(TAG, "onHandlerCreateSuccess");
        if (chatChannel == null || !CrossServiceChatHelper.isCrossServiceGroup(chatChannel)) {
            return;
        }
        if (this.sAttributeCache.containsKey(chatChannel.channelID)) {
            String strRemove = this.sAttributeCache.remove(chatChannel.channelID);
            if (CrossServiceChatHelper.hasMemberAttribute(chatChannel.channelID)) {
                return;
            }
            sendMemberAttributes(chatChannel.channelID, strRemove);
            return;
        }
        Log.d(TAG, "Not found cross service group cache!!!");
    }

    public void onHandlerSendMemberAttributeSuccess(ChatChannel chatChannel, MsgItem msgItem) {
        Log.d(TAG, "onHandlerSendMemberAttributeSuccess");
        if (chatChannel == null || msgItem == null) {
            return;
        }
        try {
            if (msgItem.isMemberAttributeMsg() && CrossServiceChatHelper.isCrossServiceGroup(chatChannel)) {
                CrossServiceChatHelper.setMemberAttribute(chatChannel.channelID, true);
            }
        } catch (Exception e) {
            Log.e(TAG, "onHandlerSendMemberAttributeSuccess", e);
        }
    }
}
