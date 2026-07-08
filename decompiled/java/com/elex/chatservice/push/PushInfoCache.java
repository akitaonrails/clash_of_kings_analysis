package com.elex.chatservice.push;

import android.util.Log;

/* JADX INFO: loaded from: classes3.dex */
public class PushInfoCache {
    private static final String TAG = "PushInfoCache";
    private static volatile PushInfoCache sInstance;
    private String baiduChannelId;
    private String baiduUserId;
    private boolean cache;
    private String platform;
    private String reason;
    private String token;

    public static PushInfoCache getInstance() {
        if (sInstance == null) {
            synchronized (PushInfoCache.class) {
                if (sInstance == null) {
                    sInstance = new PushInfoCache();
                }
            }
        }
        return sInstance;
    }

    private PushInfoCache() {
    }

    public void cache(String str, String str2, String str3, String str4) {
        Log.d(TAG, "PushInfoCache cache platform:" + str);
        this.platform = str;
        this.baiduUserId = str2;
        this.baiduChannelId = str3;
        this.reason = str4;
        this.cache = true;
    }

    public void cache(String str, String str2, String str3) {
        Log.d(TAG, "PushInfoCache cache platform:" + str);
        this.platform = str;
        this.token = str2;
        this.reason = str3;
        this.cache = true;
    }

    public boolean hasCache() {
        return this.cache;
    }

    public String getBaiduUserId() {
        return this.baiduUserId;
    }

    public String getBaiduChannelId() {
        return this.baiduChannelId;
    }

    public String getToken() {
        return this.token;
    }

    public String getPlatform() {
        return this.platform;
    }

    public String getReason() {
        return this.reason;
    }
}
