package com.elex.chatservice.chatui.video.impl;

import android.app.Activity;
import android.graphics.Point;
import android.net.Uri;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.ViewGroup;
import android.view.WindowManager;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.video.IVideoInfo;
import com.elex.chatservice.chatui.video.IVideoPlayer;
import com.elex.chatservice.view.video.FullScreenVideoFloatView;
import com.elex.chatservice.view.video.VideoPlayListener;

/* JADX INFO: loaded from: classes.dex */
public class BaseVideoPlayer implements IVideoPlayer, VideoPlayListener {
    private static final String TAG = "BaseVideoPlayer";
    protected Activity mActivity;
    protected IVideoInfo mIVideoInfo;
    protected FullScreenVideoFloatView mPlayerView;
    private boolean mViewRemove = false;

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayPrepared() {
    }

    public void onVideoPlayFinish() {
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public void showVideo(Activity activity, IVideoInfo iVideoInfo) {
        this.mActivity = activity;
        this.mIVideoInfo = iVideoInfo;
        addVideoToWindow();
        initVideoPlayer();
        addListener();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public boolean playVideo() {
        try {
            FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
            if (fullScreenVideoFloatView == null) {
                return false;
            }
            fullScreenVideoFloatView.playVideo();
            return true;
        } catch (Exception e) {
            SDKLog.e(TAG, "playVideo err:", e);
            return false;
        }
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public void skipVideo() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.stopVideo();
            removeVideoFromWindow();
        }
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public void stopVideo() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.stopVideo();
            removeVideoFromWindow();
        }
        this.mPlayerView = null;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public void onResume() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.onResume();
        }
    }

    @Override // com.elex.chatservice.chatui.video.IVideoPlayer
    public void onPause() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.onPause();
        }
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStart() {
        SDKLog.d(TAG, "onPlayStart");
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStop() {
        release();
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayComplete() {
        release();
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayError() {
        release();
    }

    public void release() {
        SDKLog.d(TAG, "release");
        hideSkipView();
        removeVideoFromWindow();
        onVideoPlayFinish();
        removeListener();
    }

    private void addListener() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.setListener(this);
        }
    }

    private void removeListener() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.setListener(null);
        }
    }

    private void hideSkipView() {
        FullScreenVideoFloatView fullScreenVideoFloatView = this.mPlayerView;
        if (fullScreenVideoFloatView != null) {
            fullScreenVideoFloatView.setSkipViewVisibility(false);
        }
    }

    protected void addVideoToWindow() {
        try {
            IVideoInfo iVideoInfo = this.mIVideoInfo;
            if (iVideoInfo != null && iVideoInfo.isCanPlay() && UIManager.checkActivity(this.mActivity)) {
                this.mPlayerView = createPlayView(this.mActivity);
                WindowManager windowManager = (WindowManager) this.mActivity.getSystemService("window");
                WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams();
                layoutParams.flags = 67368;
                layoutParams.gravity = 8388659;
                layoutParams.format = 1;
                Point point = new Point();
                windowManager.getDefaultDisplay().getRealSize(point);
                layoutParams.width = point.x;
                layoutParams.height = point.y;
                windowManager.addView(this.mPlayerView, layoutParams);
                this.mViewRemove = false;
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "addVideoToWindow err:", e);
            onPlayError();
        }
    }

    protected FullScreenVideoFloatView createPlayView(Activity activity) {
        try {
            FullScreenVideoFloatView fullScreenVideoFloatView = (FullScreenVideoFloatView) LayoutInflater.from(activity).inflate(R.layout.chat_ui_full_screen_video, (ViewGroup) null);
            boolean z = false;
            fullScreenVideoFloatView.setShowLoadEnable(false);
            fullScreenVideoFloatView.setShowPlayEnable(false);
            IVideoInfo iVideoInfo = this.mIVideoInfo;
            fullScreenVideoFloatView.setShowSkipEnable(iVideoInfo != null && iVideoInfo.isSkipEnable());
            fullScreenVideoFloatView.setShowControllerEnable(false);
            IVideoInfo iVideoInfo2 = this.mIVideoInfo;
            fullScreenVideoFloatView.setShowSkipTvEnable(iVideoInfo2 != null && iVideoInfo2.isSkipTvEnable());
            IVideoInfo iVideoInfo3 = this.mIVideoInfo;
            fullScreenVideoFloatView.setSkipStartOffset(iVideoInfo3 == null ? 0 : iVideoInfo3.getSkipStartOffset());
            IVideoInfo iVideoInfo4 = this.mIVideoInfo;
            if (iVideoInfo4 != null && iVideoInfo4.isSkipAlwaysShow()) {
                z = true;
            }
            fullScreenVideoFloatView.setSkipAlwaysShow(z);
            return fullScreenVideoFloatView;
        } catch (Exception e) {
            SDKLog.e(TAG, "createPlayView err:", e);
            return null;
        }
    }

    private void initVideoPlayer() {
        try {
            IVideoInfo iVideoInfo = this.mIVideoInfo;
            if (iVideoInfo != null && iVideoInfo.isCanPlay()) {
                Uri videoUri = this.mIVideoInfo.getVideoUri();
                if (videoUri != null) {
                    SDKLog.d(TAG, "uri:" + videoUri);
                    this.mPlayerView.setVideoURI(videoUri);
                    return;
                }
                String videoPath = this.mIVideoInfo.getVideoPath();
                if (TextUtils.isEmpty(videoPath)) {
                    throw new IllegalArgumentException("Not found video!");
                }
                SDKLog.d(TAG, "path:" + videoPath);
                this.mPlayerView.setVideoURI(videoPath);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "initVideoPlayer err:", e);
            onPlayError();
        }
    }

    protected void removeVideoFromWindow() {
        SDKLog.d(TAG, "removeVideoFromWindow");
        try {
            if (!UIManager.checkActivity(this.mActivity) || this.mViewRemove || this.mPlayerView == null) {
                return;
            }
            SDKLog.d(TAG, "removeVideoFromWindow");
            this.mActivity.getWindowManager().removeViewImmediate(this.mPlayerView);
            this.mViewRemove = true;
            this.mPlayerView = null;
        } catch (Exception e) {
            SDKLog.e(TAG, "removeVideoFromWindow err:", e);
        }
    }
}
