package com.elex.chatservice.model.ntptime;

/* JADX INFO: loaded from: classes3.dex */
public interface CacheInterface {
    public static final String KEY_CACHED_BOOT_TIME = "com.elex.chatservice.model.ntptime.cached_boot_time";
    public static final String KEY_CACHED_DEVICE_UPTIME = "com.elex.chatservice.model.ntptime.cached_device_uptime";
    public static final String KEY_CACHED_SNTP_TIME = "com.elex.chatservice.model.ntptime.cached_sntp_time";

    void clear();

    long get(String str, long j);

    void put(String str, long j);
}
