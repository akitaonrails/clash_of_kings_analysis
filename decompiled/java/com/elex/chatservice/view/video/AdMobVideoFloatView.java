package com.elex.chatservice.view.video;

import android.content.Context;
import android.media.MediaPlayer;
import android.net.Uri;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.view.video.VideoControllerView;

/* JADX INFO: loaded from: classes3.dex */
public class AdMobVideoFloatView extends FrameLayout {
    private static final String TAG = "AdMobVideoFloatView";
    private View.OnClickListener mClickListener;
    private View.OnClickListener mCloseListener;
    private ImageView mCloseView;
    private View.OnClickListener mCloseWrapListener;
    private MediaPlayer.OnCompletionListener mCompletionListener;
    private VideoControllerView.OnControlStatusListener mControlStatusListener;
    private VideoControllerView mController;
    private TextView mCountTimerView;
    private int mCurrentPosition;
    private VideoDot mDot;
    private MediaPlayer.OnErrorListener mErrorListener;
    private MediaPlayer.OnInfoListener mInfoListener;
    private VideoPlayListener mListener;
    private ProgressBar mLoadProgressBar;
    private ImageView mPlayButton;
    private MediaPlayer.OnPreparedListener mPreparedListener;
    private boolean mShowControllerEnable;
    private boolean mShowLoadEnable;
    private boolean mShowPlayEnable;
    private View.OnTouchListener mTouchListener;
    private Uri mUri;
    private LinearLayout mVideoCloseView;
    private FrameLayout mVideoOverlayView;
    private AdMobVideoView mVideoView;

    public AdMobVideoFloatView(Context context) {
        super(context);
        this.mShowLoadEnable = false;
        this.mShowPlayEnable = false;
        this.mShowControllerEnable = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!AdMobVideoFloatView.this.mVideoView.isPlaying() || AdMobVideoFloatView.this.mController.isShowing() || !AdMobVideoFloatView.this.mShowControllerEnable) {
                    return true;
                }
                AdMobVideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mCloseWrapListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(AdMobVideoFloatView.TAG, "close click.");
                if (AdMobVideoFloatView.this.mCloseListener != null) {
                    AdMobVideoFloatView.this.mCloseListener.onClick(view);
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AdMobVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                AdMobVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.4
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.5
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener == null) {
                    return true;
                }
                AdMobVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.6
            /* JADX WARN: Removed duplicated region for block: B:10:0x002e  */
            @Override // android.media.MediaPlayer.OnInfoListener
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public boolean onInfo(android.media.MediaPlayer r2, int r3, int r4) {
                /*
                    r1 = this;
                    java.lang.StringBuilder r2 = new java.lang.StringBuilder
                    java.lang.String r0 = "onInfo what:"
                    r2.<init>(r0)
                    r2.append(r3)
                    java.lang.String r0 = ", extra:"
                    r2.append(r0)
                    r2.append(r4)
                    java.lang.String r2 = r2.toString()
                    java.lang.String r4 = "AdMobVideoFloatView"
                    com.elex.chatservice.chatui.log.SDKLog.d(r4, r2)
                    r2 = 3
                    r4 = 1
                    if (r3 == r2) goto L2e
                    r2 = 701(0x2bd, float:9.82E-43)
                    if (r3 == r2) goto L28
                    r2 = 702(0x2be, float:9.84E-43)
                    if (r3 == r2) goto L2e
                    goto L56
                L28:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r4)
                    goto L56
                L2e:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    r3 = 0
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r3)
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    if (r2 == 0) goto L45
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    r2.onPlayStart()
                L45:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    if (r2 == 0) goto L56
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    r2.onPlay()
                L56:
                    return r4
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.AdMobVideoFloatView.AnonymousClass6.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.7
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (AdMobVideoFloatView.this.mDot != null) {
                    AdMobVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.8
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onStart");
                AdMobVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPause");
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    public AdMobVideoFloatView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mShowLoadEnable = false;
        this.mShowPlayEnable = false;
        this.mShowControllerEnable = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!AdMobVideoFloatView.this.mVideoView.isPlaying() || AdMobVideoFloatView.this.mController.isShowing() || !AdMobVideoFloatView.this.mShowControllerEnable) {
                    return true;
                }
                AdMobVideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mCloseWrapListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(AdMobVideoFloatView.TAG, "close click.");
                if (AdMobVideoFloatView.this.mCloseListener != null) {
                    AdMobVideoFloatView.this.mCloseListener.onClick(view);
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AdMobVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                AdMobVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.4
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.5
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener == null) {
                    return true;
                }
                AdMobVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.6
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    java.lang.StringBuilder r2 = new java.lang.StringBuilder
                    java.lang.String r0 = "onInfo what:"
                    r2.<init>(r0)
                    r2.append(r3)
                    java.lang.String r0 = ", extra:"
                    r2.append(r0)
                    r2.append(r4)
                    java.lang.String r2 = r2.toString()
                    java.lang.String r4 = "AdMobVideoFloatView"
                    com.elex.chatservice.chatui.log.SDKLog.d(r4, r2)
                    r2 = 3
                    r4 = 1
                    if (r3 == r2) goto L2e
                    r2 = 701(0x2bd, float:9.82E-43)
                    if (r3 == r2) goto L28
                    r2 = 702(0x2be, float:9.84E-43)
                    if (r3 == r2) goto L2e
                    goto L56
                L28:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r4)
                    goto L56
                L2e:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    r3 = 0
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r3)
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    if (r2 == 0) goto L45
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    r2.onPlayStart()
                L45:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    if (r2 == 0) goto L56
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    r2.onPlay()
                L56:
                    return r4
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.AdMobVideoFloatView.AnonymousClass6.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.7
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (AdMobVideoFloatView.this.mDot != null) {
                    AdMobVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.8
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onStart");
                AdMobVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPause");
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    public AdMobVideoFloatView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mShowLoadEnable = false;
        this.mShowPlayEnable = false;
        this.mShowControllerEnable = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (!AdMobVideoFloatView.this.mVideoView.isPlaying() || AdMobVideoFloatView.this.mController.isShowing() || !AdMobVideoFloatView.this.mShowControllerEnable) {
                    return true;
                }
                AdMobVideoFloatView.this.mController.show();
                return true;
            }
        };
        this.mCloseWrapListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(AdMobVideoFloatView.TAG, "close click.");
                if (AdMobVideoFloatView.this.mCloseListener != null) {
                    AdMobVideoFloatView.this.mCloseListener.onClick(view);
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AdMobVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                AdMobVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.4
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.5
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i2, int i22) {
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
                if (AdMobVideoFloatView.this.mListener == null) {
                    return true;
                }
                AdMobVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.6
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    java.lang.StringBuilder r2 = new java.lang.StringBuilder
                    java.lang.String r0 = "onInfo what:"
                    r2.<init>(r0)
                    r2.append(r3)
                    java.lang.String r0 = ", extra:"
                    r2.append(r0)
                    r2.append(r4)
                    java.lang.String r2 = r2.toString()
                    java.lang.String r4 = "AdMobVideoFloatView"
                    com.elex.chatservice.chatui.log.SDKLog.d(r4, r2)
                    r2 = 3
                    r4 = 1
                    if (r3 == r2) goto L2e
                    r2 = 701(0x2bd, float:9.82E-43)
                    if (r3 == r2) goto L28
                    r2 = 702(0x2be, float:9.84E-43)
                    if (r3 == r2) goto L2e
                    goto L56
                L28:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r4)
                    goto L56
                L2e:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    r3 = 0
                    com.elex.chatservice.view.video.AdMobVideoFloatView.access$500(r2, r3)
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    if (r2 == 0) goto L45
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$600(r2)
                    r2.onPlayStart()
                L45:
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    if (r2 == 0) goto L56
                    com.elex.chatservice.view.video.AdMobVideoFloatView r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r2 = com.elex.chatservice.view.video.AdMobVideoFloatView.access$700(r2)
                    r2.onPlay()
                L56:
                    return r4
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.AdMobVideoFloatView.AnonymousClass6.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.7
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (AdMobVideoFloatView.this.mListener != null) {
                    AdMobVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (AdMobVideoFloatView.this.mDot != null) {
                    AdMobVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.AdMobVideoFloatView.8
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onStart");
                AdMobVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(AdMobVideoFloatView.TAG, "onPause");
                AdMobVideoFloatView.this.updatePlayButton(false);
                AdMobVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mVideoView = (AdMobVideoView) findViewById(R.id.ad_mob_video_container);
        this.mVideoOverlayView = (FrameLayout) findViewById(R.id.ad_mob_video_overlay_container);
        this.mPlayButton = (ImageView) findViewById(R.id.ad_mob_video_play);
        this.mLoadProgressBar = (ProgressBar) findViewById(R.id.ad_mob_video_progress_bar);
        this.mVideoCloseView = (LinearLayout) findViewById(R.id.ad_mob_video_close_container);
        this.mCountTimerView = (TextView) findViewById(R.id.ad_mob_video_count_timer);
        this.mCloseView = (ImageView) findViewById(R.id.ad_mob_video_close_icon);
        VideoControllerView videoControllerView = new VideoControllerView(getContext());
        this.mController = videoControllerView;
        videoControllerView.setAnchorView(this);
        this.mController.setMediaPlayer(this.mVideoView);
        this.mVideoView.setOnCompletionListener(this.mCompletionListener);
        this.mVideoView.setOnErrorListener(this.mErrorListener);
        this.mVideoView.setOnInfoListener(this.mInfoListener);
        this.mVideoView.setOnPreparedListener(this.mPreparedListener);
        this.mController.setOnControlStatusListener(this.mControlStatusListener);
        this.mPlayButton.setOnClickListener(this.mClickListener);
        this.mCloseView.setOnClickListener(this.mCloseWrapListener);
        setOnTouchListener(this.mTouchListener);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateLoadStatus(boolean z) {
        if (this.mLoadProgressBar != null) {
            this.mLoadProgressBar.setVisibility((this.mShowLoadEnable && z) ? 0 : 8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updatePlayButton(boolean z) {
        ImageView imageView = this.mPlayButton;
        if (imageView == null) {
            return;
        }
        if (this.mShowPlayEnable) {
            imageView.setVisibility(z ? 8 : 0);
        } else {
            imageView.setVisibility(8);
        }
    }

    public void setVideoURI(String str) {
        Uri uri = Uri.parse(str);
        this.mUri = uri;
        this.mVideoView.setVideoURI(uri);
        SDKLog.d(TAG, "setVideoURI Uri:" + this.mUri);
        this.mDot = new VideoDot();
    }

    public void setVideoURI(Uri uri) {
        this.mUri = uri;
        this.mVideoView.setVideoURI(uri);
        SDKLog.d(TAG, "setVideoURI Uri:" + this.mUri);
        this.mDot = new VideoDot();
    }

    public void playVideo() {
        SDKLog.d(TAG, "playVideo");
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
        VideoPlayListener videoPlayListener;
        try {
            try {
                AdMobVideoView adMobVideoView = this.mVideoView;
                if (adMobVideoView != null && adMobVideoView.isPlaying()) {
                    this.mVideoView.stopPlayback();
                }
                VideoDot videoDot = this.mDot;
                if (videoDot != null) {
                    videoDot.dot();
                }
                videoPlayListener = this.mListener;
                if (videoPlayListener == null) {
                    return;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "stopVideo err:", e);
                videoPlayListener = this.mListener;
                if (videoPlayListener == null) {
                    return;
                }
            }
            videoPlayListener.onPlayStop();
        } catch (Throwable th) {
            VideoPlayListener videoPlayListener2 = this.mListener;
            if (videoPlayListener2 != null) {
                videoPlayListener2.onPlayStop();
            }
            throw th;
        }
    }

    public void setListener(VideoPlayListener videoPlayListener) {
        this.mListener = videoPlayListener;
    }

    public void setOnCloseListener(View.OnClickListener onClickListener) {
        this.mCloseListener = onClickListener;
    }

    public void onResume() {
        SDKLog.d(TAG, "onResume currentPosition:" + this.mCurrentPosition);
        int i = this.mCurrentPosition;
        if (i > 0) {
            this.mVideoView.seekTo(i);
        }
        this.mVideoView.start();
    }

    public void onPause() {
        SDKLog.d(TAG, "onPause");
        this.mCurrentPosition = this.mVideoView.getCurrentPosition();
        if (this.mVideoView.isPlaying()) {
            this.mVideoView.pause();
        }
        updatePlayButton(false);
        updateLoadStatus(false);
    }

    public int getDuration() {
        AdMobVideoView adMobVideoView = this.mVideoView;
        if (adMobVideoView == null) {
            return 0;
        }
        return adMobVideoView.getDuration();
    }

    public int getCurrentPosition() {
        AdMobVideoView adMobVideoView = this.mVideoView;
        if (adMobVideoView == null) {
            return 0;
        }
        return adMobVideoView.getCurrentPosition();
    }

    public void setDuration(int i) {
        SDKLog.d(TAG, "setDuration duration:" + i);
        this.mCountTimerView.setVisibility(i > 0 ? 0 : 4);
        this.mCountTimerView.setText(i + "");
    }
}
