package com.twitter.sdk.android.tweetui;

import android.content.Intent;
import android.media.MediaPlayer;
import android.net.Uri;
import android.view.View;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.twitter.sdk.android.core.IntentUtils;
import com.twitter.sdk.android.core.Twitter;
import com.twitter.sdk.android.tweetui.PlayerActivity;
import com.twitter.sdk.android.tweetui.internal.SwipeToDismissTouchListener;
import com.twitter.sdk.android.tweetui.internal.VideoControlView;
import com.twitter.sdk.android.tweetui.internal.VideoView;

/* JADX INFO: loaded from: classes3.dex */
class PlayerController {
    private static final String TAG = "PlayerController";
    final TextView callToActionView;
    final SwipeToDismissTouchListener.Callback callback;
    boolean isPlaying = true;
    final View rootView;
    int seekPosition;
    final VideoControlView videoControlView;
    final ProgressBar videoProgressView;
    final VideoView videoView;

    PlayerController(View view, SwipeToDismissTouchListener.Callback callback) {
        this.rootView = view;
        this.videoView = (VideoView) view.findViewById(R.id.video_view);
        this.videoControlView = (VideoControlView) view.findViewById(R.id.video_control_view);
        this.videoProgressView = (ProgressBar) view.findViewById(R.id.video_progress_view);
        this.callToActionView = (TextView) view.findViewById(R.id.call_to_action_view);
        this.callback = callback;
    }

    PlayerController(View view, VideoView videoView, VideoControlView videoControlView, ProgressBar progressBar, TextView textView, SwipeToDismissTouchListener.Callback callback) {
        this.rootView = view;
        this.videoView = videoView;
        this.videoControlView = videoControlView;
        this.videoProgressView = progressBar;
        this.callToActionView = textView;
        this.callback = callback;
    }

    void prepare(PlayerActivity.PlayerItem playerItem) {
        try {
            setUpCallToAction(playerItem);
            setUpMediaControl(playerItem.looping, playerItem.showVideoControls);
            this.videoView.setOnTouchListener(SwipeToDismissTouchListener.createFromView(this.videoView, this.callback));
            this.videoView.setOnPreparedListener(new MediaPlayer.OnPreparedListener() { // from class: com.twitter.sdk.android.tweetui.PlayerController.1
                @Override // android.media.MediaPlayer.OnPreparedListener
                public void onPrepared(MediaPlayer mediaPlayer) {
                    PlayerController.this.videoProgressView.setVisibility(8);
                }
            });
            this.videoView.setOnInfoListener(new MediaPlayer.OnInfoListener() { // from class: com.twitter.sdk.android.tweetui.PlayerController.2
                @Override // android.media.MediaPlayer.OnInfoListener
                public boolean onInfo(MediaPlayer mediaPlayer, int i, int i2) {
                    if (i == 702) {
                        PlayerController.this.videoProgressView.setVisibility(8);
                        return true;
                    }
                    if (i != 701) {
                        return false;
                    }
                    PlayerController.this.videoProgressView.setVisibility(0);
                    return true;
                }
            });
            this.videoView.setVideoURI(Uri.parse(playerItem.url), playerItem.looping);
            this.videoView.requestFocus();
        } catch (Exception e) {
            Twitter.getLogger().e(TAG, "Error occurred during video playback", e);
        }
    }

    void onResume() {
        int i = this.seekPosition;
        if (i != 0) {
            this.videoView.seekTo(i);
        }
        if (this.isPlaying) {
            this.videoView.start();
            this.videoControlView.update();
        }
    }

    void onPause() {
        this.isPlaying = this.videoView.isPlaying();
        this.seekPosition = this.videoView.getCurrentPosition();
        this.videoView.pause();
    }

    void onDestroy() {
        this.videoView.stopPlayback();
    }

    void setUpMediaControl(boolean z, boolean z2) {
        if (z && !z2) {
            setUpLoopControl();
        } else {
            setUpMediaControl();
        }
    }

    void setUpLoopControl() {
        this.videoControlView.setVisibility(4);
        this.videoView.setOnClickListener(new View.OnClickListener() { // from class: com.twitter.sdk.android.tweetui.PlayerController.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (PlayerController.this.videoView.isPlaying()) {
                    PlayerController.this.videoView.pause();
                } else {
                    PlayerController.this.videoView.start();
                }
            }
        });
    }

    void setUpMediaControl() {
        this.videoView.setMediaController(this.videoControlView);
    }

    void setUpCallToAction(PlayerActivity.PlayerItem playerItem) {
        if (playerItem.callToActionText == null || playerItem.callToActionUrl == null) {
            return;
        }
        this.callToActionView.setVisibility(0);
        this.callToActionView.setText(playerItem.callToActionText);
        setUpCallToActionListener(playerItem.callToActionUrl);
        setUpRootViewOnClickListener();
    }

    void setUpCallToActionListener(final String str) {
        this.callToActionView.setOnClickListener(new View.OnClickListener() { // from class: com.twitter.sdk.android.tweetui.PlayerController.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                IntentUtils.safeStartActivity(PlayerController.this.callToActionView.getContext(), new Intent("android.intent.action.VIEW", Uri.parse(str)));
            }
        });
    }

    void setUpRootViewOnClickListener() {
        this.rootView.setOnClickListener(new View.OnClickListener() { // from class: com.twitter.sdk.android.tweetui.PlayerController.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (PlayerController.this.callToActionView.getVisibility() == 0) {
                    PlayerController.this.callToActionView.setVisibility(8);
                } else {
                    PlayerController.this.callToActionView.setVisibility(0);
                }
            }
        });
    }
}
