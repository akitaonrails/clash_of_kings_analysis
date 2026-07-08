package com.hcg.cok.admob;

import android.app.Activity;
import android.content.Context;
import android.util.Log;
import com.elex.chatservice.admob.AdMobApi;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.OnUserEarnedRewardListener;
import com.google.android.gms.ads.rewarded.RewardItem;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;

/* JADX INFO: loaded from: classes5.dex */
public class GoogleAdMobApiImpl extends RewardedAdLoadCallback implements AdMobApi {
    private static final String TAG = "GoogleAdMobApiImpl";
    private static volatile boolean sInit;
    private Context mContext;
    private AdMobApi.OnPlayListener mPlayListener;
    private boolean mPlaySuccess;
    private RewardedAd mRewardedAd;
    private String mUnitId;
    private int mErrorCode = -1;
    FullScreenContentCallback fullScreenContentCallback = new FullScreenContentCallback() { // from class: com.hcg.cok.admob.GoogleAdMobApiImpl.2
        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdImpression() {
        }

        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdFailedToShowFullScreenContent(AdError adError) {
            super.onAdFailedToShowFullScreenContent(adError);
            Log.d(GoogleAdMobApiImpl.TAG, "onRewardedAdFailedToShow errorCode:" + adError.toString());
            GoogleAdMobApiImpl.this.mPlaySuccess = false;
            GoogleAdMobApiImpl.this.mErrorCode = adError.getCode();
        }

        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdShowedFullScreenContent() {
            super.onAdShowedFullScreenContent();
        }

        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdDismissedFullScreenContent() {
            super.onAdDismissedFullScreenContent();
            if (GoogleAdMobApiImpl.this.mPlayListener != null) {
                GoogleAdMobApiImpl.this.mPlayListener.onPlayResult(GoogleAdMobApiImpl.this.mUnitId, GoogleAdMobApiImpl.this.mPlaySuccess, GoogleAdMobApiImpl.this.mErrorCode);
            }
        }
    };

    @Override // com.elex.chatservice.admob.AdMobApi
    public void onPause() {
    }

    @Override // com.elex.chatservice.admob.AdMobApi
    public void onResume() {
    }

    @Override // com.elex.chatservice.admob.AdMobApi
    public void initAdMob(Activity activity, String str, final AdMobApi.OnLoadListener onLoadListener) {
        Log.d(TAG, "initAdMob unitId:" + str);
        this.mContext = activity;
        this.mUnitId = str;
        initialize();
        RewardedAd.load(activity, str, new AdRequest.Builder().build(), new RewardedAdLoadCallback() { // from class: com.hcg.cok.admob.GoogleAdMobApiImpl.1
            @Override // com.google.android.gms.ads.AdLoadCallback
            public void onAdLoaded(RewardedAd rewardedAd) {
                super.onAdLoaded(rewardedAd);
                Log.d(GoogleAdMobApiImpl.TAG, "AdMob load success.");
                GoogleAdMobApiImpl.this.mRewardedAd = rewardedAd;
                GoogleAdMobApiImpl.this.mRewardedAd.setFullScreenContentCallback(GoogleAdMobApiImpl.this.fullScreenContentCallback);
                AdMobApi.OnLoadListener onLoadListener2 = onLoadListener;
                if (onLoadListener2 != null) {
                    onLoadListener2.onLoadResult(GoogleAdMobApiImpl.this.mUnitId, true, -1);
                }
            }

            @Override // com.google.android.gms.ads.AdLoadCallback
            public void onAdFailedToLoad(LoadAdError loadAdError) {
                super.onAdFailedToLoad(loadAdError);
                Log.d(GoogleAdMobApiImpl.TAG, "AdMob load failed, errorCode:" + loadAdError.toString());
                GoogleAdMobApiImpl.this.mRewardedAd = null;
                AdMobApi.OnLoadListener onLoadListener2 = onLoadListener;
                if (onLoadListener2 != null) {
                    onLoadListener2.onLoadResult(GoogleAdMobApiImpl.this.mUnitId, false, loadAdError.getCode());
                }
            }
        });
    }

    @Override // com.elex.chatservice.admob.AdMobApi
    public void showAdMob(Activity activity, AdMobApi.OnPlayListener onPlayListener) {
        Log.d(TAG, "showAdMob");
        this.mPlayListener = onPlayListener;
        if (isCanShowAdMob()) {
            this.mRewardedAd.show(activity, new OnUserEarnedRewardListener() { // from class: com.hcg.cok.admob.GoogleAdMobApiImpl.3
                @Override // com.google.android.gms.ads.OnUserEarnedRewardListener
                public void onUserEarnedReward(RewardItem rewardItem) {
                    GoogleAdMobApiImpl.this.mPlaySuccess = true;
                }
            });
            return;
        }
        AdMobApi.OnPlayListener onPlayListener2 = this.mPlayListener;
        if (onPlayListener2 != null) {
            onPlayListener2.onPlayResult(this.mUnitId, false, -1);
        }
    }

    @Override // com.elex.chatservice.admob.AdMobApi
    public boolean isCanShowAdMob() {
        Log.d(TAG, "isCanShowAdMob");
        return this.mRewardedAd != null;
    }

    @Override // com.elex.chatservice.admob.AdMobApi
    public void onDestroy() {
        this.mContext = null;
        this.mRewardedAd = null;
    }

    private void initialize() {
        if (sInit) {
            return;
        }
        MobileAds.initialize(this.mContext.getApplicationContext());
        sInit = true;
    }
}
