package com.elex.chatservice.model.ntptime;

import android.content.Context;
import android.content.SharedPreferences;

/* JADX INFO: loaded from: classes3.dex */
class SharedPreferenceCacheImpl implements CacheInterface {
    private static final String KEY_CACHED_SHARED_PREFS = "com.elex.chatservice.model.ntptime.shared_preferences";
    private SharedPreferences _sharedPreferences;

    public SharedPreferenceCacheImpl(Context context) {
        this._sharedPreferences = context.getSharedPreferences(KEY_CACHED_SHARED_PREFS, 0);
    }

    @Override // com.elex.chatservice.model.ntptime.CacheInterface
    public void put(String str, long j) {
        this._sharedPreferences.edit().putLong(str, j).apply();
    }

    @Override // com.elex.chatservice.model.ntptime.CacheInterface
    public long get(String str, long j) {
        return this._sharedPreferences.getLong(str, j);
    }

    @Override // com.elex.chatservice.model.ntptime.CacheInterface
    public void clear() {
        remove(CacheInterface.KEY_CACHED_BOOT_TIME);
        remove(CacheInterface.KEY_CACHED_DEVICE_UPTIME);
        remove(CacheInterface.KEY_CACHED_SNTP_TIME);
    }

    private void remove(String str) {
        this._sharedPreferences.edit().remove(str).apply();
    }
}
