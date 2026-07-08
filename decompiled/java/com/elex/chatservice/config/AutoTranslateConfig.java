package com.elex.chatservice.config;

import com.elex.chatservice.chatui.log.SDKLog;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class AutoTranslateConfig {
    private static final int DEFAULT_MAX_REQUEST = 5;
    private static final String TAG = "AutoTranslateConfig";
    private int historyCount = 0;
    private int chatViewCount = 0;
    private int[] postArray = new int[0];
    private int[] channelTypeArray = new int[0];
    private int maxRequestCount = 5;

    public int getHistoryCount() {
        return this.historyCount;
    }

    public void setHistoryCount(int i) {
        this.historyCount = i;
    }

    public int getChatViewCount() {
        return this.chatViewCount;
    }

    public void setChatViewCount(int i) {
        this.chatViewCount = i;
    }

    public int[] getPostArray() {
        return this.postArray;
    }

    public void setPostArray(int[] iArr) {
        this.postArray = iArr;
    }

    public int[] getChannelTypeArray() {
        return this.channelTypeArray;
    }

    public void setChannelTypeArray(int[] iArr) {
        this.channelTypeArray = iArr;
    }

    public int getMaxRequestCount() {
        return this.maxRequestCount;
    }

    public void setMaxRequestCount(int i) {
        this.maxRequestCount = i;
    }

    public void copy(AutoTranslateConfig autoTranslateConfig) {
        this.historyCount = autoTranslateConfig.historyCount;
        this.chatViewCount = autoTranslateConfig.chatViewCount;
        this.postArray = autoTranslateConfig.postArray;
        this.channelTypeArray = autoTranslateConfig.channelTypeArray;
        this.maxRequestCount = autoTranslateConfig.maxRequestCount;
    }

    public static AutoTranslateConfig parse(JSONObject jSONObject) {
        JSONObject jSONObjectOptJSONObject;
        JSONArray jSONArrayOptJSONArray;
        JSONArray jSONArrayOptJSONArray2;
        AutoTranslateConfig autoTranslateConfig = new AutoTranslateConfig();
        try {
            if (!jSONObject.has("message_auto_translate") || (jSONObjectOptJSONObject = jSONObject.optJSONObject("message_auto_translate")) == null) {
                return autoTranslateConfig;
            }
            if (jSONObjectOptJSONObject.has("history_count")) {
                autoTranslateConfig.setHistoryCount(jSONObjectOptJSONObject.optInt("history_count", 0));
            }
            if (jSONObjectOptJSONObject.has("enter_chat_view_count")) {
                autoTranslateConfig.setChatViewCount(jSONObjectOptJSONObject.optInt("enter_chat_view_count", 0));
            }
            if (jSONObjectOptJSONObject.has("post_array") && (jSONArrayOptJSONArray2 = jSONObjectOptJSONObject.optJSONArray("post_array")) != null) {
                int[] iArr = new int[jSONArrayOptJSONArray2.length()];
                for (int i = 0; i < jSONArrayOptJSONArray2.length(); i++) {
                    iArr[i] = jSONArrayOptJSONArray2.optInt(i, -1);
                }
                autoTranslateConfig.setPostArray(iArr);
            }
            if (jSONObjectOptJSONObject.has("channel_type_array") && (jSONArrayOptJSONArray = jSONObjectOptJSONObject.optJSONArray("channel_type_array")) != null) {
                int[] iArr2 = new int[jSONArrayOptJSONArray.length()];
                for (int i2 = 0; i2 < jSONArrayOptJSONArray.length(); i2++) {
                    iArr2[i2] = jSONArrayOptJSONArray.optInt(i2, -1);
                }
                autoTranslateConfig.setChannelTypeArray(iArr2);
            }
            if (jSONObjectOptJSONObject.has("max_count_per_request")) {
                autoTranslateConfig.setMaxRequestCount(jSONObjectOptJSONObject.optInt("max_count_per_request", 5));
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "parse error", e);
        }
        return autoTranslateConfig;
    }
}
