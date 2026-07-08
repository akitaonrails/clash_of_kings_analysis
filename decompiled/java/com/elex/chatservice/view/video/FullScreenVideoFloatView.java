package com.elex.chatservice.view.video;

import android.content.Context;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.CountDownTimer;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.util.Log;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.view.video.VideoControllerView;

/* JADX INFO: loaded from: classes3.dex */
public class FullScreenVideoFloatView extends FrameLayout {
    private final String TAG;
    private View.OnClickListener mClickListener;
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
    private boolean mShowSkipEnable;
    private boolean mSkipAlwaysShow;
    private boolean mSkipEnable;
    private View.OnClickListener mSkipListener;
    private LinearLayout mSkipLv;
    private TextView mSkipText;
    private boolean mSkipTvEnable;
    private ImageView mSkipView;
    private View.OnTouchListener mTouchListener;
    private Uri mUri;
    private FrameLayout mVideoOverlayView;
    private FrameLayout mVideoSkipView;
    private FullScreenVideoView mVideoView;
    private CountDownTimer skipOffsetTimer;
    private int skipStartShowOffset;

    public FullScreenVideoFloatView(Context context) {
        super(context);
        this.TAG = getClass().getSimpleName();
        this.mShowLoadEnable = true;
        this.mShowPlayEnable = true;
        this.mShowControllerEnable = true;
        this.mShowSkipEnable = false;
        this.mSkipEnable = false;
        this.mSkipTvEnable = false;
        this.mSkipAlwaysShow = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying() && !FullScreenVideoFloatView.this.mController.isShowing() && FullScreenVideoFloatView.this.mShowControllerEnable) {
                    FullScreenVideoFloatView.this.mController.show();
                }
                if (!FullScreenVideoFloatView.this.IsSkipViewShowing()) {
                    FullScreenVideoFloatView.this.mSkipView.setVisibility(FullScreenVideoFloatView.this.mShowSkipEnable ? 0 : 4);
                    FullScreenVideoFloatView.this.mSkipText.setVisibility(FullScreenVideoFloatView.this.mSkipTvEnable ? 0 : 8);
                    FullScreenVideoFloatView.this.invalidate();
                    FullScreenVideoFloatView.this.mSkipEnable = true;
                    FullScreenVideoFloatView.this.stopSkipOffsetTimer();
                }
                return true;
            }
        };
        this.mSkipListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "skip click.");
                if (FullScreenVideoFloatView.this.mSkipEnable) {
                    if (FullScreenVideoFloatView.this.mSkipTvEnable) {
                        if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                            FullScreenVideoFloatView.this.onPause();
                        }
                        if (FullScreenVideoFloatView.this.mListener != null) {
                            FullScreenVideoFloatView.this.mListener.onPlayStop();
                            return;
                        }
                        return;
                    }
                    FullScreenVideoFloatView.this.stopVideo();
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                FullScreenVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.5
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.6
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener == null) {
                    return true;
                }
                FullScreenVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.7
            /* JADX WARN: Removed duplicated region for block: B:10:0x0032  */
            @Override // android.media.MediaPlayer.OnInfoListener
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public boolean onInfo(android.media.MediaPlayer r3, int r4, int r5) {
                /*
                    r2 = this;
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    java.lang.String r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$000(r3)
                    java.lang.StringBuilder r0 = new java.lang.StringBuilder
                    java.lang.String r1 = "onInfo what:"
                    r0.<init>(r1)
                    r0.append(r4)
                    java.lang.String r1 = ", extra:"
                    r0.append(r1)
                    r0.append(r5)
                    java.lang.String r5 = r0.toString()
                    com.elex.chatservice.chatui.log.SDKLog.d(r3, r5)
                    r3 = 3
                    r5 = 1
                    if (r4 == r3) goto L32
                    r3 = 701(0x2bd, float:9.82E-43)
                    if (r4 == r3) goto L2c
                    r3 = 702(0x2be, float:9.84E-43)
                    if (r4 == r3) goto L32
                    goto L5a
                L2c:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r5)
                    goto L5a
                L32:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    r4 = 0
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r4)
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    if (r3 == 0) goto L49
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    r3.onPlayStart()
                L49:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    if (r3 == 0) goto L5a
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    r3.onPlay()
                L5a:
                    return r5
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.FullScreenVideoFloatView.AnonymousClass7.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.8
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (FullScreenVideoFloatView.this.mDot != null) {
                    FullScreenVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.9
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onStart");
                FullScreenVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPause");
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    public FullScreenVideoFloatView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.TAG = getClass().getSimpleName();
        this.mShowLoadEnable = true;
        this.mShowPlayEnable = true;
        this.mShowControllerEnable = true;
        this.mShowSkipEnable = false;
        this.mSkipEnable = false;
        this.mSkipTvEnable = false;
        this.mSkipAlwaysShow = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying() && !FullScreenVideoFloatView.this.mController.isShowing() && FullScreenVideoFloatView.this.mShowControllerEnable) {
                    FullScreenVideoFloatView.this.mController.show();
                }
                if (!FullScreenVideoFloatView.this.IsSkipViewShowing()) {
                    FullScreenVideoFloatView.this.mSkipView.setVisibility(FullScreenVideoFloatView.this.mShowSkipEnable ? 0 : 4);
                    FullScreenVideoFloatView.this.mSkipText.setVisibility(FullScreenVideoFloatView.this.mSkipTvEnable ? 0 : 8);
                    FullScreenVideoFloatView.this.invalidate();
                    FullScreenVideoFloatView.this.mSkipEnable = true;
                    FullScreenVideoFloatView.this.stopSkipOffsetTimer();
                }
                return true;
            }
        };
        this.mSkipListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "skip click.");
                if (FullScreenVideoFloatView.this.mSkipEnable) {
                    if (FullScreenVideoFloatView.this.mSkipTvEnable) {
                        if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                            FullScreenVideoFloatView.this.onPause();
                        }
                        if (FullScreenVideoFloatView.this.mListener != null) {
                            FullScreenVideoFloatView.this.mListener.onPlayStop();
                            return;
                        }
                        return;
                    }
                    FullScreenVideoFloatView.this.stopVideo();
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                FullScreenVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.5
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.6
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener == null) {
                    return true;
                }
                FullScreenVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.7
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    java.lang.String r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$000(r3)
                    java.lang.StringBuilder r0 = new java.lang.StringBuilder
                    java.lang.String r1 = "onInfo what:"
                    r0.<init>(r1)
                    r0.append(r4)
                    java.lang.String r1 = ", extra:"
                    r0.append(r1)
                    r0.append(r5)
                    java.lang.String r5 = r0.toString()
                    com.elex.chatservice.chatui.log.SDKLog.d(r3, r5)
                    r3 = 3
                    r5 = 1
                    if (r4 == r3) goto L32
                    r3 = 701(0x2bd, float:9.82E-43)
                    if (r4 == r3) goto L2c
                    r3 = 702(0x2be, float:9.84E-43)
                    if (r4 == r3) goto L32
                    goto L5a
                L2c:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r5)
                    goto L5a
                L32:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    r4 = 0
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r4)
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    if (r3 == 0) goto L49
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    r3.onPlayStart()
                L49:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    if (r3 == 0) goto L5a
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    r3.onPlay()
                L5a:
                    return r5
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.FullScreenVideoFloatView.AnonymousClass7.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.8
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (FullScreenVideoFloatView.this.mDot != null) {
                    FullScreenVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.9
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onStart");
                FullScreenVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPause");
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    public FullScreenVideoFloatView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.TAG = getClass().getSimpleName();
        this.mShowLoadEnable = true;
        this.mShowPlayEnable = true;
        this.mShowControllerEnable = true;
        this.mShowSkipEnable = false;
        this.mSkipEnable = false;
        this.mSkipTvEnable = false;
        this.mSkipAlwaysShow = false;
        this.mTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying() && !FullScreenVideoFloatView.this.mController.isShowing() && FullScreenVideoFloatView.this.mShowControllerEnable) {
                    FullScreenVideoFloatView.this.mController.show();
                }
                if (!FullScreenVideoFloatView.this.IsSkipViewShowing()) {
                    FullScreenVideoFloatView.this.mSkipView.setVisibility(FullScreenVideoFloatView.this.mShowSkipEnable ? 0 : 4);
                    FullScreenVideoFloatView.this.mSkipText.setVisibility(FullScreenVideoFloatView.this.mSkipTvEnable ? 0 : 8);
                    FullScreenVideoFloatView.this.invalidate();
                    FullScreenVideoFloatView.this.mSkipEnable = true;
                    FullScreenVideoFloatView.this.stopSkipOffsetTimer();
                }
                return true;
            }
        };
        this.mSkipListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "skip click.");
                if (FullScreenVideoFloatView.this.mSkipEnable) {
                    if (FullScreenVideoFloatView.this.mSkipTvEnable) {
                        if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                            FullScreenVideoFloatView.this.onPause();
                        }
                        if (FullScreenVideoFloatView.this.mListener != null) {
                            FullScreenVideoFloatView.this.mListener.onPlayStop();
                            return;
                        }
                        return;
                    }
                    FullScreenVideoFloatView.this.stopVideo();
                }
            }
        };
        this.mClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (FullScreenVideoFloatView.this.mVideoView.isPlaying()) {
                    return;
                }
                FullScreenVideoFloatView.this.playVideo();
            }
        };
        this.mCompletionListener = new MediaPlayer.OnCompletionListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.5
            @Override // android.media.MediaPlayer.OnCompletionListener
            public void onCompletion(MediaPlayer mediaPlayer) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayComplete();
                }
            }
        };
        this.mErrorListener = new MediaPlayer.OnErrorListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.6
            @Override // android.media.MediaPlayer.OnErrorListener
            public boolean onError(MediaPlayer mediaPlayer, int i2, int i22) {
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
                if (FullScreenVideoFloatView.this.mListener == null) {
                    return true;
                }
                FullScreenVideoFloatView.this.mListener.onPlayError();
                return true;
            }
        };
        this.mInfoListener = new MediaPlayer.OnInfoListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.7
            @Override // android.media.MediaPlayer.OnInfoListener
            public boolean onInfo(MediaPlayer v, int v2, int v3) {
                /*
                    this = this;
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    java.lang.String r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$000(r3)
                    java.lang.StringBuilder r0 = new java.lang.StringBuilder
                    java.lang.String r1 = "onInfo what:"
                    r0.<init>(r1)
                    r0.append(r4)
                    java.lang.String r1 = ", extra:"
                    r0.append(r1)
                    r0.append(r5)
                    java.lang.String r5 = r0.toString()
                    com.elex.chatservice.chatui.log.SDKLog.d(r3, r5)
                    r3 = 3
                    r5 = 1
                    if (r4 == r3) goto L32
                    r3 = 701(0x2bd, float:9.82E-43)
                    if (r4 == r3) goto L2c
                    r3 = 702(0x2be, float:9.84E-43)
                    if (r4 == r3) goto L32
                    goto L5a
                L2c:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r5)
                    goto L5a
                L32:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    r4 = 0
                    com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1300(r3, r4)
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    if (r3 == 0) goto L49
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoPlayListener r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1100(r3)
                    r3.onPlayStart()
                L49:
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    if (r3 == 0) goto L5a
                    com.elex.chatservice.view.video.FullScreenVideoFloatView r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.this
                    com.elex.chatservice.view.video.VideoDot r3 = com.elex.chatservice.view.video.FullScreenVideoFloatView.access$1400(r3)
                    r3.onPlay()
                L5a:
                    return r5
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.video.FullScreenVideoFloatView.AnonymousClass7.onInfo(android.media.MediaPlayer, int, int):boolean");
            }
        };
        this.mPreparedListener = new MediaPlayer.OnPreparedListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.8
            @Override // android.media.MediaPlayer.OnPreparedListener
            public void onPrepared(MediaPlayer mediaPlayer) {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPrepared duration:" + mediaPlayer.getDuration() + ", currentPosition:" + mediaPlayer.getCurrentPosition());
                if (FullScreenVideoFloatView.this.mListener != null) {
                    FullScreenVideoFloatView.this.mListener.onPlayPrepared();
                }
                if (FullScreenVideoFloatView.this.mDot != null) {
                    FullScreenVideoFloatView.this.mDot.onReady();
                }
            }
        };
        this.mControlStatusListener = new VideoControllerView.OnControlStatusListener() { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.9
            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onStart() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onStart");
                FullScreenVideoFloatView.this.updatePlayButton(true);
            }

            @Override // com.elex.chatservice.view.video.VideoControllerView.OnControlStatusListener
            public void onPause() {
                SDKLog.d(FullScreenVideoFloatView.this.TAG, "onPause");
                FullScreenVideoFloatView.this.updatePlayButton(false);
                FullScreenVideoFloatView.this.updateLoadStatus(false);
            }
        };
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void startSkipOffsetTimer() {
        Log.i(this.TAG, "start count down time to show skip view--mskipEnable:" + this.mShowSkipEnable + " mSkipTvEnable:" + this.mSkipTvEnable);
        if (!this.mShowSkipEnable || IsSkipViewShowing() || this.skipStartShowOffset <= 0) {
            return;
        }
        CountDownTimer countDownTimer = new CountDownTimer(this.skipStartShowOffset * 1000, 1000L) { // from class: com.elex.chatservice.view.video.FullScreenVideoFloatView.1
            @Override // android.os.CountDownTimer
            public void onTick(long j) {
                Log.i(FullScreenVideoFloatView.this.TAG, "onTick" + j);
            }

            @Override // android.os.CountDownTimer
            public void onFinish() {
                Log.i(FullScreenVideoFloatView.this.TAG, "onFinish:begin To show skip");
                FullScreenVideoFloatView.this.mSkipView.setVisibility(FullScreenVideoFloatView.this.mShowSkipEnable ? 0 : 4);
                FullScreenVideoFloatView.this.mSkipText.setVisibility(FullScreenVideoFloatView.this.mSkipTvEnable ? 0 : 8);
                FullScreenVideoFloatView.this.mSkipEnable = true;
                FullScreenVideoFloatView.this.invalidate();
            }
        };
        this.skipOffsetTimer = countDownTimer;
        countDownTimer.start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopSkipOffsetTimer() {
        CountDownTimer countDownTimer = this.skipOffsetTimer;
        if (countDownTimer != null) {
            countDownTimer.cancel();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean IsSkipViewShowing() {
        ImageView imageView = this.mSkipView;
        return imageView != null && imageView.isShown();
    }

    private void initView() {
        this.mVideoView = (FullScreenVideoView) findViewById(R.id.screen_video_container);
        this.mVideoOverlayView = (FrameLayout) findViewById(R.id.screen_video_overlay_container);
        this.mPlayButton = (ImageView) findViewById(R.id.screen_video_play);
        this.mLoadProgressBar = (ProgressBar) findViewById(R.id.screen_video_progress_bar);
        this.mVideoSkipView = (FrameLayout) findViewById(R.id.screen_video_skip_container);
        this.mCountTimerView = (TextView) findViewById(R.id.screen_video_count_timer);
        this.mSkipLv = (LinearLayout) findViewById(R.id.screen_video_play_guide_skip_lv);
        this.mSkipView = (ImageView) findViewById(R.id.screen_video_skip_icon);
        this.mSkipText = (TextView) findViewById(R.id.screen_video_skip_tv);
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
        this.mVideoSkipView.setOnClickListener(this.mSkipListener);
        this.mSkipView.setOnClickListener(this.mSkipListener);
        setOnTouchListener(this.mTouchListener);
        this.mSkipText.setText(LanguageManager.getLangByKey(LanguageKeys.SKIP_TEXT));
        this.mSkipText.invalidate();
        String splashSkipUrl = VideoManager.getInstance().getSplashManager().getSplashSkipUrl();
        if (TextUtils.isEmpty(splashSkipUrl)) {
            this.mSkipView.setImageResource(R.drawable.cs_play_video_speed);
        } else {
            Glide.with(getContext()).load(splashSkipUrl).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.cs_play_video_speed).error(R.drawable.cs_play_video_speed)).into(this.mSkipView);
        }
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
        SDKLog.d(this.TAG, "setVideoURI Uri:" + this.mUri);
        this.mDot = new VideoDot();
    }

    public void setVideoURI(Uri uri) {
        this.mUri = uri;
        this.mVideoView.setVideoURI(uri);
        SDKLog.d(this.TAG, "setVideoURI Uri:" + this.mUri);
        this.mDot = new VideoDot();
    }

    public void playVideo() {
        SDKLog.d(this.TAG, "playVideo");
        this.mVideoView.requestFocus();
        this.mVideoView.start();
        this.mController.updatePausePlay();
        startSkipOffsetTimer();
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
                FullScreenVideoView fullScreenVideoView = this.mVideoView;
                if (fullScreenVideoView != null && fullScreenVideoView.isPlaying()) {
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
                SDKLog.e(this.TAG, "stopVideo err:", e);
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

    public void onResume() {
        SDKLog.d(this.TAG, "onResume currentPosition:" + this.mCurrentPosition);
        int i = this.mCurrentPosition;
        if (i > 0) {
            this.mVideoView.seekTo(i);
        }
        this.mVideoView.start();
    }

    public void onPause() {
        SDKLog.d(this.TAG, "onPause");
        this.mCurrentPosition = this.mVideoView.getCurrentPosition();
        if (this.mVideoView.isPlaying()) {
            this.mVideoView.pause();
        }
        updatePlayButton(false);
        updateLoadStatus(false);
    }

    public int getDuration() {
        FullScreenVideoView fullScreenVideoView = this.mVideoView;
        if (fullScreenVideoView == null) {
            return 0;
        }
        return fullScreenVideoView.getDuration();
    }

    public int getCurrentPosition() {
        FullScreenVideoView fullScreenVideoView = this.mVideoView;
        if (fullScreenVideoView == null) {
            return 0;
        }
        return fullScreenVideoView.getCurrentPosition();
    }

    public void setShowLoadEnable(boolean z) {
        this.mShowLoadEnable = z;
    }

    public void setShowPlayEnable(boolean z) {
        this.mShowPlayEnable = z;
    }

    public void setShowSkipEnable(boolean z) {
        this.mShowSkipEnable = z;
    }

    public void setShowSkipTvEnable(boolean z) {
        this.mSkipTvEnable = z;
    }

    public void setSkipAlwaysShow(boolean z) {
        this.mSkipAlwaysShow = z;
    }

    public void setSkipStartOffset(int i) {
        this.skipStartShowOffset = i;
    }

    public void setSkipViewVisibility(boolean z) {
        SDKLog.d(this.TAG, "setSkipViewVisibility visibility:" + z);
        this.mVideoSkipView.setVisibility((this.mShowSkipEnable && z) ? 0 : 4);
    }

    public void setSkipDuration(int i) {
        if (this.mSkipAlwaysShow) {
            return;
        }
        this.mSkipEnable = i <= 0;
        SDKLog.d(this.TAG, "setSkipDuration duration:" + i + ", skipEnable" + this.mSkipEnable);
        setSkipViewVisibility(true);
        TextView textView = this.mCountTimerView;
        if (textView != null) {
            textView.setVisibility(this.mSkipEnable ? 8 : 0);
            this.mCountTimerView.setText("" + i);
        }
        ImageView imageView = this.mSkipView;
        if (imageView != null) {
            imageView.setVisibility(this.mSkipEnable ? 0 : 4);
            this.mSkipView.invalidate();
        }
    }

    public void setShowControllerEnable(boolean z) {
        this.mShowControllerEnable = z;
    }

    public void resumeVideo() {
        FullScreenVideoView fullScreenVideoView = this.mVideoView;
        if (fullScreenVideoView != null) {
            fullScreenVideoView.resume();
        }
    }
}
