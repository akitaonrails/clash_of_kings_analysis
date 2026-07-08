package com.elex.chatservice.admob;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.admob.AdMobApi;
import com.elex.chatservice.chatui.log.SDKLog;
import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public class AdMobManager {
    protected static final int READY_COUNT = 1;
    protected static final int RETRY_COUNT = 3;
    private static final String TAG = "AdMobManager";
    public static final String UNIT_ID = "ca-app-pub-7293997795495989/5817426327";
    public static final String UNIT_ID_TEST = "ca-app-pub-3940256099942544/5224354917";
    private Activity mContext;
    private final Map<String, AdMobEngine> mEngines = new ConcurrentHashMap();
    private Handler mHandler;

    private static class Instance {
        static final AdMobManager instance = new AdMobManager();

        private Instance() {
        }
    }

    public static AdMobManager getInstance() {
        return Instance.instance;
    }

    public void init(Activity activity) {
        this.mContext = activity;
        this.mHandler = new Handler(Looper.getMainLooper());
    }

    public void initAdMob(String str) {
        initAdMob(str, null);
    }

    public void initAdMob(String str, AdMobApi.OnLoadListener onLoadListener) {
        initAdMob(str, 1, 3, onLoadListener);
    }

    public void initAdMob(String str, int i, int i2) {
        initAdMob(str, i, i2, null);
    }

    public void initAdMob(final String str, final int i, final int i2, final AdMobApi.OnLoadListener onLoadListener) {
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.admob.AdMobManager.1
            @Override // java.lang.Runnable
            public void run() {
                AdMobManager.this.initAdMobOnMainThread(str, i, i2, onLoadListener);
            }
        });
    }

    public boolean isCanShowAdMob(final String str) {
        try {
            if (isMainThread()) {
                return isCanShowAdMobOnMainThread(str);
            }
            final CountDownLatch countDownLatch = new CountDownLatch(1);
            final boolean[] zArr = new boolean[1];
            this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.admob.AdMobManager.2
                @Override // java.lang.Runnable
                public void run() {
                    zArr[0] = AdMobManager.this.isCanShowAdMobOnMainThread(str);
                    countDownLatch.countDown();
                }
            });
            countDownLatch.await(2L, TimeUnit.SECONDS);
            SDKLog.d(TAG, "isCanShowAdMob result:" + zArr[0]);
            return zArr[0];
        } catch (Exception e) {
            SDKLog.e(TAG, "isCanShowAdMob err:", e);
            return false;
        }
    }

    public boolean isCanShowAdMob() {
        return isCanShowAdMob(null);
    }

    public void showAdMob(final Activity activity, final String str, final AdMobApi.OnPlayListener onPlayListener) {
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.admob.AdMobManager.3
            @Override // java.lang.Runnable
            public void run() {
                AdMobManager.this.showAdMobOnMainThread(activity, str, onPlayListener);
            }
        });
    }

    public void showAdMob(final Activity activity, final AdMobApi.OnPlayListener onPlayListener) {
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.admob.AdMobManager.4
            @Override // java.lang.Runnable
            public void run() {
                AdMobManager.this.showAdMobOnMainThread(activity, null, onPlayListener);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void initAdMobOnMainThread(String str, int i, int i2, AdMobApi.OnLoadListener onLoadListener) {
        if (!TextUtils.isEmpty(str)) {
            prepareAdMob(str, i, i2, onLoadListener);
            return;
        }
        Log.e(TAG, "Context or UnitId is null!");
        if (onLoadListener != null) {
            onLoadListener.onLoadResult(str, false, -1);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showAdMobOnMainThread(Activity activity, String str, AdMobApi.OnPlayListener onPlayListener) {
        if (activity == null || activity.isFinishing()) {
            return;
        }
        if (TextUtils.isEmpty(str)) {
            for (AdMobEngine adMobEngine : this.mEngines.values()) {
                if (adMobEngine != null && adMobEngine.isCanShowAdMob()) {
                    adMobEngine.showAdMob(activity, onPlayListener);
                    return;
                }
            }
            return;
        }
        if (this.mEngines.containsKey(str)) {
            this.mEngines.get(str).showAdMob(activity, onPlayListener);
        }
    }

    public boolean isCanShowAdMobOnMainThread(String str) {
        AdMobEngine adMobEngine;
        if (!TextUtils.isEmpty(str)) {
            return this.mEngines.containsKey(str) && (adMobEngine = this.mEngines.get(str)) != null && adMobEngine.isCanShowAdMob();
        }
        for (AdMobEngine adMobEngine2 : this.mEngines.values()) {
            if (adMobEngine2 != null && adMobEngine2.isCanShowAdMob()) {
                return true;
            }
        }
        return false;
    }

    private void prepareAdMob(String str) {
        AdMobEngine adMobEngine = this.mEngines.get(str);
        if (adMobEngine == null) {
            adMobEngine = new AdMobEngine(this.mContext, str);
            this.mEngines.put(str, adMobEngine);
        }
        adMobEngine.prepareAdMob();
    }

    private void prepareAdMob(String str, int i, int i2, AdMobApi.OnLoadListener onLoadListener) {
        AdMobEngine adMobEngine = this.mEngines.get(str);
        if (adMobEngine == null) {
            adMobEngine = new AdMobEngine(this.mContext, str, i, i2);
            this.mEngines.put(str, adMobEngine);
        }
        adMobEngine.prepareAdMob(onLoadListener);
    }

    public void onResume() {
        Iterator<AdMobEngine> it = this.mEngines.values().iterator();
        while (it.hasNext()) {
            it.next().onResume();
        }
    }

    public void onPause() {
        Iterator<AdMobEngine> it = this.mEngines.values().iterator();
        while (it.hasNext()) {
            it.next().onPause();
        }
    }

    public void onDestroy() {
        this.mHandler.removeCallbacks(null);
        Iterator<AdMobEngine> it = this.mEngines.values().iterator();
        while (it.hasNext()) {
            it.next().onDestroy();
        }
        this.mEngines.clear();
    }

    private boolean isMainThread() {
        try {
            return Looper.getMainLooper() == Looper.myLooper();
        } catch (Exception unused) {
            return false;
        }
    }
}
