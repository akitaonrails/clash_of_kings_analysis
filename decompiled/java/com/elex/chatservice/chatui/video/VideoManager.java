package com.elex.chatservice.chatui.video;

import com.elex.chatservice.chatui.video.impl.PlayerGuideVideoPlayer;

/* JADX INFO: loaded from: classes.dex */
public class VideoManager {
    private static final String TAG = "VideoManager";
    private AdMobManager mAdMobManger;
    private PlayerGuideVideoPlayer mPlayer;
    private SplashVideoManager mSplashManager;

    private static class Instance {
        public static final VideoManager instance = new VideoManager();

        private Instance() {
        }
    }

    public static VideoManager getInstance() {
        return Instance.instance;
    }

    private VideoManager() {
        this.mSplashManager = new SplashVideoManager();
        this.mAdMobManger = new AdMobManager();
    }

    public SplashVideoManager getSplashManager() {
        return this.mSplashManager;
    }

    public AdMobManager getAdMobManger() {
        return this.mAdMobManger;
    }

    public void setPlayerGuideVideoPlayer(PlayerGuideVideoPlayer playerGuideVideoPlayer) {
        this.mPlayer = playerGuideVideoPlayer;
    }

    public void onResume() {
        SplashVideoManager splashVideoManager = this.mSplashManager;
        if (splashVideoManager != null) {
            splashVideoManager.onResume();
        }
        PlayerGuideVideoPlayer playerGuideVideoPlayer = this.mPlayer;
        if (playerGuideVideoPlayer != null) {
            playerGuideVideoPlayer.onResume();
        }
    }

    public void onPause() {
        SplashVideoManager splashVideoManager = this.mSplashManager;
        if (splashVideoManager != null) {
            splashVideoManager.onPause();
        }
        PlayerGuideVideoPlayer playerGuideVideoPlayer = this.mPlayer;
        if (playerGuideVideoPlayer != null) {
            playerGuideVideoPlayer.onPause();
        }
    }
}
