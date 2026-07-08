package com.elex.chatservice.chatui.video.impl;

import android.app.Activity;
import android.os.CountDownTimer;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.video.IVideoInfo;
import com.elex.chatservice.chatui.video.SplashVideoManager;

/* JADX INFO: loaded from: classes.dex */
public class SplashVideoPlayer extends BaseVideoPlayer {
    private static final String TAG = "SplashVideoPlayer";
    private CountDownTimer mDownTimer;
    private SplashVideoManager mManager;
    private int mSkipDuration;
    private int mSkipMaxDuration;

    static /* synthetic */ int access$010(SplashVideoPlayer splashVideoPlayer) {
        int i = splashVideoPlayer.mSkipDuration;
        splashVideoPlayer.mSkipDuration = i - 1;
        return i;
    }

    public SplashVideoPlayer(SplashVideoManager splashVideoManager) {
        this.mManager = splashVideoManager;
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.chatui.video.IVideoPlayer
    public void showVideo(Activity activity, IVideoInfo iVideoInfo) {
        super.showVideo(activity, iVideoInfo);
        setSkipMaxDuration();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.chatui.video.IVideoPlayer
    public boolean playVideo() {
        boolean zPlayVideo = super.playVideo();
        if (!zPlayVideo) {
            release();
        }
        return zPlayVideo;
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.chatui.video.IVideoPlayer
    public void onResume() {
        super.onResume();
        if (this.mPlayerView != null) {
            SDKLog.d(TAG, "duration:" + this.mPlayerView.getDuration() + ", currentPosition" + this.mPlayerView.getCurrentPosition());
            if (getDuration() > 0) {
                startCountTimer();
            }
        }
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.chatui.video.IVideoPlayer
    public void onPause() {
        super.onPause();
        stopCountTimer();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStart() {
        super.onPlayStart();
        startCountTimer();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer
    public void release() {
        super.release();
        stopCountTimer();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer
    public void onVideoPlayFinish() {
        SplashVideoManager splashVideoManager = this.mManager;
        if (splashVideoManager != null) {
            splashVideoManager.onSplashVideoFinish();
        }
    }

    private int getSKipMaxDuration() {
        return this.mSkipMaxDuration;
    }

    private void setSkipMaxDuration() {
        if (this.mIVideoInfo == null || !this.mIVideoInfo.isSkipEnable()) {
            return;
        }
        this.mSkipMaxDuration = this.mIVideoInfo.getSkipDuration();
    }

    private int getSkipDuration() {
        int duration = getDuration();
        int currentPosition = getCurrentPosition();
        int sKipMaxDuration = getSKipMaxDuration();
        SDKLog.d(TAG, "duration:" + duration + ", currentPosition:" + currentPosition + ", maxSkipDuration:" + sKipMaxDuration);
        return duration > sKipMaxDuration ? sKipMaxDuration - currentPosition : duration - currentPosition;
    }

    private int getDuration() {
        if (this.mPlayerView != null) {
            return this.mPlayerView.getDuration() / 1000;
        }
        return -1;
    }

    private int getCurrentPosition() {
        if (this.mPlayerView != null) {
            return (int) Math.floor(this.mPlayerView.getCurrentPosition() / 1000);
        }
        return -1;
    }

    private void stopCountTimer() {
        CountDownTimer countDownTimer = this.mDownTimer;
        if (countDownTimer != null) {
            countDownTimer.cancel();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshSkipDuration() {
        SDKLog.d(TAG, "refreshSkipDuration skipDuration:" + this.mSkipDuration);
        if (this.mPlayerView != null) {
            this.mPlayerView.setSkipDuration(this.mSkipDuration);
        }
    }

    public void startCountTimer() {
        stopCountTimer();
        int skipDuration = getSkipDuration();
        this.mSkipDuration = skipDuration;
        if (skipDuration > 0) {
            CountDownTimer countDownTimer = new CountDownTimer(this.mSkipDuration * 1000, 1000L) { // from class: com.elex.chatservice.chatui.video.impl.SplashVideoPlayer.1
                @Override // android.os.CountDownTimer
                public void onTick(long j) {
                    SplashVideoPlayer.access$010(SplashVideoPlayer.this);
                    SplashVideoPlayer.this.refreshSkipDuration();
                }

                @Override // android.os.CountDownTimer
                public void onFinish() {
                    SplashVideoPlayer.access$010(SplashVideoPlayer.this);
                    SplashVideoPlayer.this.refreshSkipDuration();
                }
            };
            this.mDownTimer = countDownTimer;
            countDownTimer.start();
        }
        refreshSkipDuration();
    }
}
