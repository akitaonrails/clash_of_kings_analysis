package com.elex.chatservice.admob;

import android.app.Activity;
import com.elex.chatservice.chatui.log.SDKLog;

/* JADX INFO: loaded from: classes.dex */
public interface AdMobApi {

    public static class AdMobApiInner implements AdMobApi {
        @Override // com.elex.chatservice.admob.AdMobApi
        public void initAdMob(Activity activity, String str, OnLoadListener onLoadListener) {
        }

        @Override // com.elex.chatservice.admob.AdMobApi
        public boolean isCanShowAdMob() {
            return false;
        }

        @Override // com.elex.chatservice.admob.AdMobApi
        public void onDestroy() {
        }

        @Override // com.elex.chatservice.admob.AdMobApi
        public void onPause() {
        }

        @Override // com.elex.chatservice.admob.AdMobApi
        public void onResume() {
        }

        @Override // com.elex.chatservice.admob.AdMobApi
        public void showAdMob(Activity activity, OnPlayListener onPlayListener) {
        }
    }

    public interface OnLoadListener {
        void onLoadResult(String str, boolean z, int i);
    }

    public interface OnPlayListener {
        void onPlayResult(String str, boolean z, int i);
    }

    void initAdMob(Activity activity, String str, OnLoadListener onLoadListener);

    boolean isCanShowAdMob();

    void onDestroy();

    void onPause();

    void onResume();

    void showAdMob(Activity activity, OnPlayListener onPlayListener);

    public static class Factory {
        private static final String GOOGLE_AD_MOB = "com.hcg.cok.admob.GoogleAdMobApiImpl";
        private static final String TAG = "AdMobApi.Factory";

        public static AdMobApi create() {
            try {
                return (AdMobApi) Class.forName(GOOGLE_AD_MOB).newInstance();
            } catch (Exception e) {
                SDKLog.d(TAG, "create error", e);
                return new AdMobApiInner();
            }
        }
    }
}
