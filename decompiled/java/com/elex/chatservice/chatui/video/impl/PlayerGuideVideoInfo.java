package com.elex.chatservice.chatui.video.impl;

import android.graphics.Rect;
import android.net.Uri;
import com.elex.chatservice.chatui.video.IVideoInfo;

/* JADX INFO: loaded from: classes.dex */
public class PlayerGuideVideoInfo implements IVideoInfo {
    private String videoPath;
    private Rect videoRect;
    private Uri videoUri;

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public int getSkipDuration() {
        return 100000;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public int getSkipStartOffset() {
        return 5;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public String getSkipUrl() {
        return null;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isCanPlay() {
        return true;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isLandscape() {
        return false;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipAlwaysShow() {
        return true;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipEnable() {
        return true;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipTvEnable() {
        return true;
    }

    public PlayerGuideVideoInfo(Uri uri, Rect rect, String str) {
        this.videoUri = uri;
        this.videoRect = rect;
        this.videoPath = str;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public Uri getVideoUri() {
        return this.videoUri;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public String getVideoPath() {
        return this.videoPath;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public Rect getVideoRect() {
        return this.videoRect;
    }
}
