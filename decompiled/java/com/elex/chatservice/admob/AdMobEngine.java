package com.elex.chatservice.admob;

import android.app.Activity;
import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.admob.AdMobApi;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes.dex */
public class AdMobEngine {
    private static final String TAG = "AdMobEngine";
    private final Activity mContext;
    private final LinkedList<AdMobApi> mReady;
    private final int mReadyCount;
    private final AtomicInteger mRetry;
    private final int mRetryCount;
    private final String mUnitId;

    public AdMobEngine(Activity activity, String str) {
        this(activity, str, 1, 3);
    }

    public AdMobEngine(Activity activity, String str, int i, int i2) {
        this.mContext = activity;
        this.mUnitId = str;
        this.mReadyCount = i;
        this.mRetryCount = i2;
        this.mRetry = new AtomicInteger();
        this.mReady = new LinkedList<>();
    }

    public boolean isCanShowAdMob() {
        Iterator<AdMobApi> it = this.mReady.iterator();
        while (it.hasNext()) {
            if (it.next().isCanShowAdMob()) {
                return true;
            }
        }
        return false;
    }

    public void showAdMob(Activity activity, AdMobApi.OnPlayListener onPlayListener) {
        if (activity == null || activity.isFinishing()) {
            return;
        }
        while (true) {
            AdMobApi adMobApiPoll = this.mReady.poll();
            if (adMobApiPoll == null) {
                break;
            } else if (adMobApiPoll.isCanShowAdMob()) {
                adMobApiPoll.showAdMob(activity, onPlayListener);
                break;
            }
        }
        prepareAdMob();
    }

    public void prepareAdMob() {
        prepareAdMob(null);
    }

    public void prepareAdMob(final AdMobApi.OnLoadListener onLoadListener) {
        if (needPrepare()) {
            boolean zIsEmpty = this.mReady.isEmpty();
            final boolean z = !zIsEmpty;
            if (!zIsEmpty && onLoadListener != null) {
                onLoadListener.onLoadResult(this.mUnitId, true, 0);
            }
            final AdMobApi adMobApiCreate = AdMobApi.Factory.create();
            adMobApiCreate.initAdMob(this.mContext, this.mUnitId, new AdMobApi.OnLoadListener() { // from class: com.elex.chatservice.admob.AdMobEngine.1
                @Override // com.elex.chatservice.admob.AdMobApi.OnLoadListener
                public void onLoadResult(String str, boolean z2, int i) {
                    AdMobApi.OnLoadListener onLoadListener2;
                    AdMobEngine.this.onPrepareAdMobResult(adMobApiCreate, str, z2, i);
                    if (z || (onLoadListener2 = onLoadListener) == null) {
                        return;
                    }
                    onLoadListener2.onLoadResult(str, z2, i);
                }
            });
            return;
        }
        this.mRetry.set(0);
        Log.d(TAG, "UnitId " + this.mUnitId + " has ready finish, ready size:" + this.mReady.size() + InstructionFileId.DOT);
        if (onLoadListener != null) {
            onLoadListener.onLoadResult(this.mUnitId, true, 0);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onPrepareAdMobResult(AdMobApi adMobApi, String str, boolean z, int i) {
        if (z) {
            this.mReady.add(adMobApi);
            this.mRetry.set(0);
            Log.d(TAG, "UnitId " + str + " has ready:" + this.mReady.size() + InstructionFileId.DOT);
        }
        prepareAdMob();
    }

    private boolean needPrepare() {
        if (this.mReady.size() >= this.mReadyCount) {
            return false;
        }
        int iIncrementAndGet = this.mRetry.incrementAndGet();
        Log.d(TAG, "UnitId " + this.mUnitId + " try count:" + iIncrementAndGet + InstructionFileId.DOT);
        return iIncrementAndGet < this.mRetryCount;
    }

    public void onResume() {
        Iterator<AdMobApi> it = this.mReady.iterator();
        while (it.hasNext()) {
            it.next().onResume();
        }
    }

    public void onPause() {
        Iterator<AdMobApi> it = this.mReady.iterator();
        while (it.hasNext()) {
            it.next().onPause();
        }
    }

    public void onDestroy() {
        Iterator<AdMobApi> it = this.mReady.iterator();
        while (it.hasNext()) {
            it.next().onDestroy();
        }
        this.mReady.clear();
        this.mRetry.set(0);
    }
}
