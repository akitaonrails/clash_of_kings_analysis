package com.elex.chatservice.model.ntptime;

import android.os.SystemClock;
import com.elex.chatservice.chatui.log.SDKLog;

/* JADX INFO: loaded from: classes3.dex */
class DiskCacheClient {
    private static final String TAG = "DiskCacheClient";
    private CacheInterface _cacheInterface = null;

    DiskCacheClient() {
    }

    void enableCacheInterface(CacheInterface cacheInterface) {
        this._cacheInterface = cacheInterface;
    }

    void clearCachedInfo() {
        clearCachedInfo(this._cacheInterface);
    }

    void clearCachedInfo(CacheInterface cacheInterface) {
        if (cacheInterface != null) {
            cacheInterface.clear();
        }
    }

    void cacheTrueTimeInfo(SntpClient sntpClient) {
        if (cacheUnavailable()) {
            return;
        }
        long cachedSntpTime = sntpClient.getCachedSntpTime();
        long cachedDeviceUptime = sntpClient.getCachedDeviceUptime();
        long j = cachedSntpTime - cachedDeviceUptime;
        SDKLog.d(TAG, String.format("Caching true time info to disk sntp [%s] device [%s] boot [%s]", Long.valueOf(cachedSntpTime), Long.valueOf(cachedDeviceUptime), Long.valueOf(j)));
        this._cacheInterface.put(CacheInterface.KEY_CACHED_BOOT_TIME, j);
        this._cacheInterface.put(CacheInterface.KEY_CACHED_DEVICE_UPTIME, cachedDeviceUptime);
        this._cacheInterface.put(CacheInterface.KEY_CACHED_SNTP_TIME, cachedSntpTime);
    }

    boolean isTrueTimeCachedFromAPreviousBoot() {
        if (cacheUnavailable() || this._cacheInterface.get(CacheInterface.KEY_CACHED_BOOT_TIME, 0L) == 0) {
            return false;
        }
        boolean z = SystemClock.elapsedRealtime() < getCachedDeviceUptime();
        SDKLog.i(TAG, "---- boot time changed " + z);
        return true ^ z;
    }

    long getCachedDeviceUptime() {
        if (cacheUnavailable()) {
            return 0L;
        }
        return this._cacheInterface.get(CacheInterface.KEY_CACHED_DEVICE_UPTIME, 0L);
    }

    long getCachedSntpTime() {
        if (cacheUnavailable()) {
            return 0L;
        }
        return this._cacheInterface.get(CacheInterface.KEY_CACHED_SNTP_TIME, 0L);
    }

    private boolean cacheUnavailable() {
        if (this._cacheInterface != null) {
            return false;
        }
        SDKLog.w(TAG, "Cannot use disk caching strategy for TrueTime. CacheInterface unavailable");
        return true;
    }
}
