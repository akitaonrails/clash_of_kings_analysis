package com.hcg.cok.admob;

import android.app.Activity;
import android.content.Context;
import com.elex.chatservice.chatui.log.SDKLog;
import com.facebook.internal.security.CertificateUtil;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdFormat;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.OnUserEarnedRewardListener;
import com.google.android.gms.ads.mediation.Adapter;
import com.google.android.gms.ads.mediation.InitializationCompleteCallback;
import com.google.android.gms.ads.mediation.MediationAdLoadCallback;
import com.google.android.gms.ads.mediation.MediationConfiguration;
import com.google.android.gms.ads.mediation.MediationRewardedAd;
import com.google.android.gms.ads.mediation.MediationRewardedAdCallback;
import com.google.android.gms.ads.mediation.MediationRewardedAdConfiguration;
import com.google.android.gms.ads.mediation.VersionInfo;
import com.google.android.gms.ads.rewarded.RewardItem;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public class GoogleAdMobAdatper extends Adapter implements MediationRewardedAd {
    private static final String AD_UNIT_KEY = "parameter";
    private static final String TAG = "GoogleAdMobAdatper";
    private MediationAdLoadCallback mAdLoadCallback;
    private RewardedAd mRewardedAd;
    private MediationRewardedAdCallback mRewardedAdCallback;
    FullScreenContentCallback fullScreenContentCallback = new FullScreenContentCallback() { // from class: com.hcg.cok.admob.GoogleAdMobAdatper.1
        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdShowedFullScreenContent() {
            SDKLog.d(GoogleAdMobAdatper.TAG, "On Rewarded Video Ad Opened");
            GoogleAdMobAdatper.this.mRewardedAdCallback.onAdOpened();
            GoogleAdMobAdatper.this.mRewardedAdCallback.onVideoStart();
        }

        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdDismissedFullScreenContent() {
            GoogleAdMobAdatper.this.mRewardedAd = null;
            SDKLog.d(GoogleAdMobAdatper.TAG, "On Rewarded Video Ad Closed");
            GoogleAdMobAdatper.this.mRewardedAdCallback.onAdClosed();
        }

        @Override // com.google.android.gms.ads.FullScreenContentCallback
        public void onAdFailedToShowFullScreenContent(AdError adError) {
            SDKLog.d(GoogleAdMobAdatper.TAG, "On Rewarded Video Ad Failed To Show");
        }
    };
    public RewardedAdLoadCallback adLoadCallback = new RewardedAdLoadCallback() { // from class: com.hcg.cok.admob.GoogleAdMobAdatper.2
        @Override // com.google.android.gms.ads.AdLoadCallback
        public void onAdLoaded(RewardedAd rewardedAd) {
            super.onAdLoaded(rewardedAd);
            SDKLog.d(GoogleAdMobAdatper.TAG, "On Rewarded Video Ad Loaded ---" + GoogleAdMobAdatper.this + ", rv:" + GoogleAdMobAdatper.this.mRewardedAd);
            GoogleAdMobAdatper.this.mRewardedAd = rewardedAd;
            GoogleAdMobAdatper.this.mRewardedAd.setFullScreenContentCallback(GoogleAdMobAdatper.this.fullScreenContentCallback);
            SDKLog.d(GoogleAdMobAdatper.TAG, "rv is Loaded:" + GoogleAdMobAdatper.this.mRewardedAd);
            GoogleAdMobAdatper googleAdMobAdatper = GoogleAdMobAdatper.this;
            googleAdMobAdatper.mRewardedAdCallback = (MediationRewardedAdCallback) googleAdMobAdatper.mAdLoadCallback.onSuccess(GoogleAdMobAdatper.this);
        }

        @Override // com.google.android.gms.ads.AdLoadCallback
        public void onAdFailedToLoad(LoadAdError loadAdError) {
            super.onAdFailedToLoad(loadAdError);
            SDKLog.d(GoogleAdMobAdatper.TAG, "On Rewarded Video Ad Failed To Load:" + loadAdError.toString() + CertificateUtil.DELIMITER + GoogleAdMobAdatper.this);
            String.valueOf(loadAdError.getCode());
            GoogleAdMobAdatper.this.mAdLoadCallback.onFailure(loadAdError);
        }
    };
    public OnUserEarnedRewardListener userEarnedRewardListener = new OnUserEarnedRewardListener() { // from class: com.hcg.cok.admob.GoogleAdMobAdatper.3
        @Override // com.google.android.gms.ads.OnUserEarnedRewardListener
        public void onUserEarnedReward(RewardItem rewardItem) {
            SDKLog.d(GoogleAdMobAdatper.TAG, "onUserEarnedReward: " + rewardItem);
            GoogleAdMobAdatper.this.mRewardedAdCallback.onVideoComplete();
            GoogleAdMobAdatper.this.mRewardedAdCallback.onUserEarnedReward(rewardItem);
        }
    };

    @Override // com.google.android.gms.ads.mediation.Adapter
    public void initialize(Context context, InitializationCompleteCallback initializationCompleteCallback, List<MediationConfiguration> list) {
        if (context instanceof Activity) {
            ArrayList arrayList = new ArrayList();
            for (MediationConfiguration mediationConfiguration : list) {
                if (mediationConfiguration.getFormat() == AdFormat.REWARDED) {
                    arrayList.add(mediationConfiguration.getServerParameters().getString("parameter"));
                }
            }
            if (arrayList.isEmpty()) {
                initializationCompleteCallback.onInitializationFailed("SDK requires an Activity context to initialize");
                return;
            }
            return;
        }
        initializationCompleteCallback.onInitializationFailed("SDK requires an Activity context to initialize");
    }

    @Override // com.google.android.gms.ads.mediation.Adapter
    public void loadRewardedAd(MediationRewardedAdConfiguration mediationRewardedAdConfiguration, MediationAdLoadCallback<MediationRewardedAd, MediationRewardedAdCallback> mediationAdLoadCallback) {
        this.mAdLoadCallback = mediationAdLoadCallback;
        RewardedAd.load(mediationRewardedAdConfiguration.getContext(), mediationRewardedAdConfiguration.getServerParameters().getString("parameter"), new AdRequest.Builder().build(), this.adLoadCallback);
        SDKLog.d(TAG, "loadAd rewarded:" + this.mRewardedAd);
    }

    @Override // com.google.android.gms.ads.mediation.MediationRewardedAd
    public void showAd(Context context) {
        RewardedAd rewardedAd = this.mRewardedAd;
        if (rewardedAd != null) {
            rewardedAd.show((Activity) context, this.userEarnedRewardListener);
        }
    }

    @Override // com.google.android.gms.ads.mediation.Adapter
    public VersionInfo getVersionInfo() {
        return new VersionInfo(0, 0, 0);
    }

    @Override // com.google.android.gms.ads.mediation.Adapter
    public VersionInfo getSDKVersionInfo() {
        return new VersionInfo(0, 0, 0);
    }
}
