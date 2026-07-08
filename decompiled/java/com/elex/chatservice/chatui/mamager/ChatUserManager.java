package com.elex.chatservice.chatui.mamager;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.model.ChatUser;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ChatUserManager {
    private static final String TAG = "ChatUserManager";
    private Map<String, ChatUser> mUserCache;

    private static class Instance {
        public static final ChatUserManager instance = new ChatUserManager();

        private Instance() {
        }
    }

    public static ChatUserManager getInstance() {
        return Instance.instance;
    }

    private ChatUserManager() {
        this.mUserCache = new ConcurrentHashMap();
    }

    public void addChatUser(ChatUser chatUser) {
        if (chatUser == null || TextUtils.isEmpty(chatUser.getUserId())) {
            return;
        }
        if (!this.mUserCache.containsKey(chatUser.getUserId())) {
            this.mUserCache.put(chatUser.getUserId(), chatUser);
        } else if (this.mUserCache.get(chatUser.getUserId()).getUpdateTime() < chatUser.getUpdateTime()) {
            this.mUserCache.put(chatUser.getUserId(), chatUser);
        } else {
            SDKLog.d(TAG, "add not valid user.");
        }
    }

    public ChatUser getChatUser(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        return this.mUserCache.get(str);
    }

    public String getChatUserName(String str) {
        ChatUser chatUser = getChatUser(str);
        if (chatUser != null) {
            return chatUser.getUserName();
        }
        return null;
    }

    public static void addChatUser(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        ChatUser chatUser = ChatUser.parse(str);
        if (chatUser != null) {
            getInstance().addChatUser(chatUser);
        } else {
            SDKLog.d(TAG, "add user failed.");
        }
    }

    public static void addChatUser(JSONObject jSONObject) {
        if (jSONObject == null) {
            return;
        }
        ChatUser chatUser = ChatUser.parse(jSONObject);
        if (chatUser != null) {
            getInstance().addChatUser(chatUser);
        } else {
            SDKLog.d(TAG, "add user failed.");
        }
    }

    public static void addChatUser(String str, String str2) {
        if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            return;
        }
        getInstance().addChatUser(new ChatUser(str, str2));
    }

    public static void addChatUser(String str, JSONObject jSONObject) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        ChatUser chatUser = ChatUser.parse(str, jSONObject);
        if (chatUser != null) {
            getInstance().addChatUser(chatUser);
        } else {
            SDKLog.d(TAG, "add user failed.");
        }
    }
}
