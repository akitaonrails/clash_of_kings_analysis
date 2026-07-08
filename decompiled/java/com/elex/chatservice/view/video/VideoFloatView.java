package com.elex.chatservice.view.video;

import android.app.Activity;
import android.content.Context;
import android.graphics.Rect;
import android.media.MediaPlayer;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.View;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.ProgressBar;
import android.widget.VideoView;
import com.elex.chatservice.R;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.video.VideoControllerView;

/* JADX INFO: loaded from: classes3.dex */
public class VideoFloatView extends FrameLayout {
    private static final String TAG = "VideoPlayerView";
    private View.OnClickListener mClickListener;
    private MediaPlayer.OnCompletionListener mCompletionListener;
    private VideoControllerView.OnControlStatusListener mControlStatusListener;
    private VideoControllerView mController;
    private int mCurrentPosition;
    private VideoDot mDot;
    private MediaPlayer.OnErrorListener mErrorListener;
    private MediaPlayer.OnInfoListener mInfoListener;
    private ProgressBar mLoadProgressBar;
    private ImageView mPlayButton;
    private MediaPlayer.OnPreparedListener mPreparedListener;
    private Rect mRect;
    private View.OnTouchListener mTouchListener;
    private String mUrl;
    private VideoView mVideoView;

    public VideoFloatView(Context context, Rect rect) {
        super(context);
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!VideoFloatView.this.mVideoView.isPlaying() || VideoFloatView.this.mController.isShowing()) {
                    return true;
                }
                VideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (VideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                VideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.3
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.4
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.5
            /* JADX WARN: Removed duplicated region for block: B:10:0x0035  */
            @Override // android.media.MediaPlayer.OnInfoListener
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public boolean onInfo(android.media.MediaPlayer r4, int r5, int r6) {
                /*
                    r3 = this;
                    java.lang.StringBuilder r4 = new java.lang.StringBuilder
                    java.lang.String r0 = "what:"
                    r4.<init>(r0)
                    r4.append(r5)
                    java.lang.String r0 = ", extra:"
                    r4.append(r0)
                    r4.append(r6)
                    java.lang.String r4 = r4.toString()
                    r6 = 1
                    java.lang.Object[] r0 = new java.lang.Object[r6]
                    r1 = 0
                    r0[r1] = r4
                    r4 = 2
                    java.lang.String r2 = "VideoPlayerView"
                    com.elex.chatservice.util.LogUtil.printVariablesWithFuctionName(r4, r2, r0)
                    r4 = 3
                    if (r5 == r4) goto L35
                    r4 = 701(0x2bd, float:9.82E-43)
                    if (r5 == r4) goto L2f
                    r4 = 702(0x2be, float:9.84E-43)
                    if (r5 == r4) goto L35
                    goto L4b
                L2f:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r6)
                    goto L4b
                L35:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r1)
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    if (r4 == 0) goto L4b
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    r4.onPlay()
                L4b:
                    return r6
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.VideoFloatView.AnonymousClass5.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.6
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                LogUtil.printVariablesWithFuctionName(2, VideoFloatView.TAG, "onPrepared");
                if (VideoFloatView.this.mDot != null) {
                    VideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.7
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mRect = rect;
        initView(getContext());
    }

    public VideoFloatView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!VideoFloatView.this.mVideoView.isPlaying() || VideoFloatView.this.mController.isShowing()) {
                    return true;
                }
                VideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (VideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                VideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.3
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.4
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.5
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    java.lang.StringBuilder r4 = new java.lang.StringBuilder
                    java.lang.String r0 = "what:"
                    r4.<init>(r0)
                    r4.append(r5)
                    java.lang.String r0 = ", extra:"
                    r4.append(r0)
                    r4.append(r6)
                    java.lang.String r4 = r4.toString()
                    r6 = 1
                    java.lang.Object[] r0 = new java.lang.Object[r6]
                    r1 = 0
                    r0[r1] = r4
                    r4 = 2
                    java.lang.String r2 = "VideoPlayerView"
                    com.elex.chatservice.util.LogUtil.printVariablesWithFuctionName(r4, r2, r0)
                    r4 = 3
                    if (r5 == r4) goto L35
                    r4 = 701(0x2bd, float:9.82E-43)
                    if (r5 == r4) goto L2f
                    r4 = 702(0x2be, float:9.84E-43)
                    if (r5 == r4) goto L35
                    goto L4b
                L2f:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r6)
                    goto L4b
                L35:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r1)
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    if (r4 == 0) goto L4b
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    r4.onPlay()
                L4b:
                    return r6
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.VideoFloatView.AnonymousClass5.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.6
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                LogUtil.printVariablesWithFuctionName(2, VideoFloatView.TAG, "onPrepared");
                if (VideoFloatView.this.mDot != null) {
                    VideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.7
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mRect = new Rect();
        initView(getContext());
    }

    public VideoFloatView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!VideoFloatView.this.mVideoView.isPlaying() || VideoFloatView.this.mController.isShowing()) {
                    return true;
                }
                VideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (VideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                VideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.3
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.4
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i2, int i22) {
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.5
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    java.lang.StringBuilder r4 = new java.lang.StringBuilder
                    java.lang.String r0 = "what:"
                    r4.<init>(r0)
                    r4.append(r5)
                    java.lang.String r0 = ", extra:"
                    r4.append(r0)
                    r4.append(r6)
                    java.lang.String r4 = r4.toString()
                    r6 = 1
                    java.lang.Object[] r0 = new java.lang.Object[r6]
                    r1 = 0
                    r0[r1] = r4
                    r4 = 2
                    java.lang.String r2 = "VideoPlayerView"
                    com.elex.chatservice.util.LogUtil.printVariablesWithFuctionName(r4, r2, r0)
                    r4 = 3
                    if (r5 == r4) goto L35
                    r4 = 701(0x2bd, float:9.82E-43)
                    if (r5 == r4) goto L2f
                    r4 = 702(0x2be, float:9.84E-43)
                    if (r5 == r4) goto L35
                    goto L4b
                L2f:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r6)
                    goto L4b
                L35:
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoFloatView.access$400(r4, r1)
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    if (r4 == 0) goto L4b
                    com.elex.chatservice.view.video.VideoFloatView r4 = com.elex.chatservice.view.video.VideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r4 = com.elex.chatservice.view.video.VideoFloatView.access$500(r4)
                    r4.onPlay()
                L4b:
                    return r6
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.VideoFloatView.AnonymousClass5.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.6
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                LogUtil.printVariablesWithFuctionName(2, VideoFloatView.TAG, "onPrepared");
                if (VideoFloatView.this.mDot != null) {
                    VideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.VideoFloatView.7
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
                VideoFloatView.this.updatePlayButton(false);
                VideoFloatView.this.updateLoadStatus(false);
            }
        };
        this.mRect = new Rect();
        initView(getContext());
    }

    private void initView(Context context) {
        this.mVideoView = new VideoView(context);
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(this.mRect.right - this.mRect.left, this.mRect.bottom - this.mRect.top);
        layoutParams.gravity = 17;
        addView(this.mVideoView, layoutParams);
        VideoControllerView videoControllerView = new VideoControllerView(context);
        this.mController = videoControllerView;
        videoControllerView.setAnchorView(this);
        this.mController.setMediaPlayer(this.mVideoView);
        this.mPlayButton = new ImageView(context);
        FrameLayout.LayoutParams layoutParams2 = new FrameLayout.LayoutParams(-2, -2);
        this.mPlayButton.setScaleType(ImageView.ScaleType.CENTER);
        layoutParams2.gravity = 17;
        addView(this.mPlayButton, layoutParams2);
        this.mPlayButton.setImageResource(R.drawable.video_play_btn);
        this.mLoadProgressBar = new ProgressBar(context, null, android.R.attr.progressBarStyleInverse);
        FrameLayout.LayoutParams layoutParams3 = new FrameLayout.LayoutParams(-2, -2);
        layoutParams3.gravity = 17;
        this.mLoadProgressBar.setVisibility(8);
        addView(this.mLoadProgressBar, layoutParams3);
        WindowManager.LayoutParams layoutParams4 = new WindowManager.LayoutParams(this.mRect.right - this.mRect.left, this.mRect.bottom - this.mRect.top, 2, 0, -2);
        layoutParams4.flags = 524328;
        layoutParams4.gravity = 51;
        layoutParams4.x = this.mRect.left;
        layoutParams4.y = this.mRect.top;
        ((Activity) context).getWindowManager().addView(this, layoutParams4);
        this.mVideoView.setOnCompletionListener(this.mCompletionListener);
        this.mVideoView.setOnErrorListener(this.mErrorListener);
        this.mVideoView.setOnInfoListener(this.mInfoListener);
        this.mVideoView.setOnPreparedListener(this.mPreparedListener);
        this.mController.setOnControlStatusListener(this.mControlStatusListener);
        this.mPlayButton.setOnClickListener(this.mClickListener);
        setOnTouchListener(this.mTouchListener);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateLoadStatus(boolean z) {
        if (this.mLoadProgressBar != null) {
            this.mLoadProgressBar.setVisibility(z ? 0 : 8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updatePlayButton(boolean z) {
        ImageView imageView = this.mPlayButton;
        if (imageView == null) {
            return;
        }
        imageView.setVisibility(z ? 8 : 0);
    }

    public void setVideoURI(String str) {
        this.mUrl = str;
        this.mVideoView.setVideoPath(str);
        LogUtil.printVariablesWithFuctionName(2, TAG, "Url:" + this.mUrl);
        this.mDot = new VideoDot();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void playVideo() {
        this.mVideoView.requestFocus();
        this.mVideoView.start();
        this.mController.updatePausePlay();
        updatePlayButton(true);
        updateLoadStatus(true);
        VideoDot videoDot = this.mDot;
        if (videoDot != null) {
            videoDot.init();
        }
    }

    public void stopVideo() {
        try {
            VideoView videoView = this.mVideoView;
            if (videoView != null && videoView.isPlaying()) {
                this.mVideoView.stopPlayback();
            }
            Activity activity = (Activity) getContext();
            if (activity != null && !activity.isFinishing()) {
                activity.getWindowManager().removeViewImmediate(this);
                VideoDot videoDot = this.mDot;
                if (videoDot != null) {
                    videoDot.dot();
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void onResume() {
        LogUtil.printVariablesWithFuctionName(2, TAG, new Object[0]);
        int i = this.mCurrentPosition;
        if (i > 0) {
            this.mVideoView.seekTo(i);
        }
    }

    public void onPause() {
        LogUtil.printVariablesWithFuctionName(2, TAG, new Object[0]);
        this.mCurrentPosition = this.mVideoView.getCurrentPosition();
        if (this.mVideoView.isPlaying()) {
            this.mVideoView.pause();
        }
        updatePlayButton(false);
        updateLoadStatus(false);
    }
}
