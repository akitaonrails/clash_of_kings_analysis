package com.elex.chatservice.chatui.video;

import android.app.Activity;
import android.os.Handler;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.video.impl.SplashVideoInfo;
import com.elex.chatservice.chatui.video.impl.SplashVideoPlayer;
import com.elex.chatservice.chatui.video.impl.SplashVideoStore;
import com.elex.chatservice.chatui.video.impl.SplashVideoStrategy;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class SplashVideoManager {
    private static final String TAG = "SplashVideoManager";
    private Activity mGameActivity;
    private Handler mHandler;
    private IVideoInfo mSplashInfo;
    private IVideoPlayer mSplashPlayer;
    private IVideoStore mSplashStore;
    private IVideoStrategy mSplashStrategy;
    private volatile boolean mSplashPlayed = false;
    private List<Listener> mListeners = new ArrayList();

    public interface Listener {
        void onSplashFinish();
    }

    public SplashVideoManager() {
        SplashVideoStore splashVideoStore = new SplashVideoStore();
        this.mSplashStore = splashVideoStore;
        this.mSplashStrategy = new SplashVideoStrategy(splashVideoStore);
        this.mSplashInfo = new SplashVideoInfo(UIManager.getContext(), this.mSplashStrategy, this.mSplashStore);
    }

    public boolean isSplashEnable() {
        return this.mSplashInfo.isCanPlay();
    }

    public void setSplashEnable(boolean z) {
        this.mSplashStore.setEnable(UIManager.getContext(), z);
    }

    public String getSplashSkipUrl() {
        return this.mSplashInfo.getSkipUrl();
    }

    public void setSplashSkipUrl(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        this.mSplashStore.setSkipUrl(UIManager.getContext(), str);
    }

    public void setStrategy(int i, int i2) {
        this.mSplashStore.setPlayInterval(UIManager.getContext(), i, i2);
    }

    public void downloadSplashVideo(String str, String str2) {
        if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            return;
        }
        SDKLog.d(TAG, "downloadSplashVideo url:" + str + ", md5:" + str2);
        if (UIManager.checkActivity(this.mGameActivity)) {
            this.mSplashStore.download(this.mGameActivity.getApplication(), str, str2);
        }
    }

    public void playSplashVideo(Activity activity) {
        SDKLog.d(TAG, "playSplashVideo");
        try {
            this.mGameActivity = activity;
            this.mHandler = new Handler();
            releaseSplashPlayer();
            SplashVideoPlayer splashVideoPlayer = new SplashVideoPlayer(this);
            this.mSplashPlayer = splashVideoPlayer;
            splashVideoPlayer.showVideo(activity, this.mSplashInfo);
            this.mSplashPlayed = this.mSplashPlayer.playVideo();
            SDKLog.d(TAG, "splashPlayed:" + this.mSplashPlayed);
            if (this.mSplashPlayed) {
                this.mSplashStore.setPlayed(this.mGameActivity.getApplication(), true);
            }
            this.mSplashStore.setPlayCallCount(this.mGameActivity.getApplication(), this.mSplashStore.getPlayCallCount(this.mGameActivity.getApplication()) + 1);
        } catch (Exception e) {
            SDKLog.e(TAG, "playSplashVideo err:", e);
        }
    }

    public void notifyGameSplashVideoStart() {
        SDKLog.d(TAG, "notifyGameSplashVideoStart");
        ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.video.SplashVideoManager.1
            @Override // java.lang.Runnable
            public void run() {
                if (SplashVideoManager.this.mSplashPlayed) {
                    ECGNativeJniAdapter.startPlayLaunchVideo();
                } else {
                    ECGNativeJniAdapter.playLaunchVideoFinish();
                }
            }
        });
    }

    public void onSplashVideoFinish() {
        SDKLog.d(TAG, "onSplashVideoFinish");
        this.mSplashPlayed = false;
        ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.video.SplashVideoManager.2
            @Override // java.lang.Runnable
            public void run() {
                ECGNativeJniAdapter.playLaunchVideoFinish();
            }
        });
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.video.SplashVideoManager.3
            @Override // java.lang.Runnable
            public void run() {
                Iterator it = SplashVideoManager.this.mListeners.iterator();
                while (it.hasNext()) {
                    Listener listener = (Listener) it.next();
                    if (listener != null) {
                        listener.onSplashFinish();
                    }
                    it.remove();
                }
            }
        });
    }

    public boolean isSplashPlayed() {
        return this.mSplashPlayed;
    }

    public void addSplashFinishListener(final Listener listener) {
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.video.SplashVideoManager.4
            @Override // java.lang.Runnable
            public void run() {
                if (SplashVideoManager.this.mListeners.contains(listener)) {
                    return;
                }
                SplashVideoManager.this.mListeners.add(listener);
            }
        });
    }

    public void onResume() {
        IVideoPlayer iVideoPlayer = this.mSplashPlayer;
        if (iVideoPlayer != null) {
            iVideoPlayer.onResume();
        }
    }

    public void onPause() {
        IVideoPlayer iVideoPlayer = this.mSplashPlayer;
        if (iVideoPlayer != null) {
            iVideoPlayer.onPause();
        }
    }

    private void releaseSplashPlayer() {
        IVideoPlayer iVideoPlayer = this.mSplashPlayer;
        if (iVideoPlayer != null) {
            iVideoPlayer.stopVideo();
            this.mSplashPlayer = null;
        }
    }
}
