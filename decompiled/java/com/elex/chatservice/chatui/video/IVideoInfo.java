package com.elex.chatservice.chatui.video;

import android.graphics.Rect;
import android.net.Uri;

/* JADX INFO: loaded from: classes.dex */
public interface IVideoInfo {
    int getSkipDuration();

    int getSkipStartOffset();

    String getSkipUrl();

    String getVideoPath();

    Rect getVideoRect();

    Uri getVideoUri();

    boolean isCanPlay();

    boolean isLandscape();

    boolean isSkipAlwaysShow();

    boolean isSkipEnable();

    boolean isSkipTvEnable();
}
