package com.elex.chatservice.chatui.video.impl;

import android.content.Context;
import android.util.Pair;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.COKPackageManager;
import com.elex.chatservice.chatui.time.TimeHelper;
import com.elex.chatservice.chatui.video.IVideoStore;
import com.elex.chatservice.chatui.video.IVideoStrategy;
import com.elex.chatservice.model.TimeManager;

/* JADX INFO: loaded from: classes.dex */
public class SplashVideoStrategy implements IVideoStrategy {
    private static final String TAG = "SplashVideoStrategy";
    private static final int TYPE_EVERY_DAY = 1;
    private static final int TYPE_INTERVAL_DAY = 2;
    private static final int TYPE_INTERVAL_TIME = 4;
    private static final int TYPE_TOTAL_TIME = 3;
    private IVideoStore mStore;

    public SplashVideoStrategy(IVideoStore iVideoStore) {
        this.mStore = iVideoStore;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStrategy
    public boolean isCanPlay(Context context) {
        boolean zIsSupportPackage = isSupportPackage(context);
        boolean zIsEnable = this.mStore.isEnable(context);
        boolean zIsFilter = isFilter(context);
        boolean z = zIsSupportPackage && zIsEnable && !zIsFilter;
        SDKLog.d(TAG, "isCanPlay isSupport:" + zIsSupportPackage + ", isEnable:" + zIsEnable + ", isFilter:" + zIsFilter);
        return z;
    }

    private boolean isFilter(Context context) {
        Pair<Integer, Integer> playInterval = this.mStore.getPlayInterval(context);
        if (playInterval == null) {
            return false;
        }
        int iIntValue = playInterval.first == null ? 0 : ((Integer) playInterval.first).intValue();
        int iIntValue2 = playInterval.second == null ? 0 : ((Integer) playInterval.second).intValue();
        if (iIntValue == 1) {
            return isEveryDayFiler(context, iIntValue2);
        }
        if (iIntValue == 2) {
            return isIntervalDayFilter(context, iIntValue2);
        }
        if (iIntValue == 3) {
            return isTotalFiler(context, iIntValue2);
        }
        if (iIntValue == 4) {
            return isIntervalTimeFilter(context, iIntValue2);
        }
        return false;
    }

    private boolean isEveryDayFiler(Context context, int i) {
        if (i <= 0) {
            return true;
        }
        int playDayCount = this.mStore.getPlayDayCount(context);
        SDKLog.d(TAG, "playDayCount:" + playDayCount + ", maxPlayDayCount:" + i);
        return playDayCount >= i;
    }

    private boolean isIntervalDayFilter(Context context, int i) {
        if (i <= 0) {
            return true;
        }
        int date = TimeHelper.getDate(this.mStore.getPlayPreviousTime(context));
        int date2 = TimeHelper.getDate(TimeManager.getInstance().getCurrentTime());
        SDKLog.d(TAG, "previousDay:" + date + ", currentDay:" + date2 + ", intervalDayCount:" + i);
        return date2 - date > i;
    }

    private boolean isTotalFiler(Context context, int i) {
        if (i <= 0) {
            return true;
        }
        int playCount = this.mStore.getPlayCount(context);
        SDKLog.d(TAG, "playCount:" + playCount + ", maxPlayCount:" + i);
        return playCount >= i;
    }

    private boolean isIntervalTimeFilter(Context context, int i) {
        if (i <= 0) {
            return true;
        }
        int playCallCount = this.mStore.getPlayCallCount(context);
        SDKLog.d(TAG, "playCallCount:" + playCallCount + ", intervalTime:" + i);
        return playCallCount % i != 0;
    }

    private boolean isSupportPackage(Context context) {
        try {
            String packageName = context.getPackageName();
            if (!COKPackageManager.isInner(packageName) && !COKPackageManager.isBeta(packageName) && !COKPackageManager.isCN1(packageName) && !COKPackageManager.isGoogle(packageName) && !COKPackageManager.isAmazon(packageName) && !COKPackageManager.isAu(packageName) && !COKPackageManager.isCafebazaar(packageName) && !COKPackageManager.isGash(packageName) && !COKPackageManager.isMycard(packageName)) {
                if (!COKPackageManager.isTstore(packageName)) {
                    return false;
                }
            }
            return true;
        } catch (Exception e) {
            SDKLog.e(TAG, "isSupport err:", e);
            return false;
        }
    }
}
