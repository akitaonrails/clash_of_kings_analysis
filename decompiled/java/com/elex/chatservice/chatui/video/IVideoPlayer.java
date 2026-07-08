package com.elex.chatservice.chatui.video;

import android.app.Activity;

/* JADX INFO: loaded from: classes.dex */
public interface IVideoPlayer {
    void onPause();

    void onResume();

    boolean playVideo();

    void showVideo(Activity activity, IVideoInfo iVideoInfo);

    void skipVideo();

    void stopVideo();
}
