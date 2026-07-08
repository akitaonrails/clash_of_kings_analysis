package com.elex.chatservice.chatui.mamager.model;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.timeline.view.fragment.TimelineFragment;
import com.google.android.gcm.GCMConstants;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ChatUser {
    private static final String TAG = "ChatUser";
    String headUrl;
    long updateTime;
    String userId;
    String userName;

    public ChatUser() {
    }

    public ChatUser(String str, String str2) {
        this.userId = str;
        this.userName = str2;
    }

    public String getUserId() {
        return this.userId;
    }

    public void setUserId(String str) {
        this.userId = str;
    }

    public String getUserName() {
        return this.userName;
    }

    public void setUserName(String str) {
        this.userName = str;
    }

    public String getHeadUrl() {
        return this.headUrl;
    }

    public void setHeadUrl(String str) {
        this.headUrl = str;
    }

    public long getUpdateTime() {
        return this.updateTime;
    }

    public void setUpdateTime(long j) {
        this.updateTime = j;
    }

    public boolean isEmpty() {
        return TextUtils.isEmpty(this.userId) || TextUtils.isEmpty(this.userName);
    }

    public static ChatUser parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                return null;
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse:", e);
            return null;
        }
    }

    public static ChatUser parse(JSONObject jSONObject) {
        JSONObject jSONObjectOptJSONObject;
        if (jSONObject == null) {
            return null;
        }
        try {
            String strOptString = jSONObject.optString(GCMConstants.EXTRA_SENDER);
            if (TextUtils.isEmpty(strOptString) || (jSONObjectOptJSONObject = jSONObject.optJSONObject("senderInfo")) == null) {
                return null;
            }
            return parse(strOptString, jSONObjectOptJSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "parse:", e);
            return null;
        }
    }

    public static ChatUser parse(String str, JSONObject jSONObject) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("UserId is null.");
            }
            if (jSONObject != null && jSONObject.length() != 0) {
                ChatUser chatUser = new ChatUser();
                chatUser.userId = str;
                if (jSONObject.has(Oauth2AccessToken.KEY_SCREEN_NAME)) {
                    chatUser.userName = jSONObject.getString(Oauth2AccessToken.KEY_SCREEN_NAME);
                }
                if (jSONObject.has("headPicUrl")) {
                    chatUser.headUrl = jSONObject.getString("headPicUrl");
                }
                if (jSONObject.has(TimelineFragment.SORT_TYPE_HOT)) {
                    chatUser.updateTime = jSONObject.getLong(TimelineFragment.SORT_TYPE_HOT);
                }
                if (chatUser.isEmpty()) {
                    return null;
                }
                return chatUser;
            }
            return null;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse:", e);
            return null;
        }
    }
}
