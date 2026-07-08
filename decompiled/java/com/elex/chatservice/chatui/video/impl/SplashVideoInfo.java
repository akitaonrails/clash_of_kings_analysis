package com.elex.chatservice.chatui.video.impl;

import android.content.Context;
import android.graphics.Rect;
import android.net.Uri;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.video.IVideoInfo;
import com.elex.chatservice.chatui.video.IVideoStore;
import com.elex.chatservice.chatui.video.IVideoStrategy;

/* JADX INFO: loaded from: classes.dex */
public class SplashVideoInfo implements IVideoInfo {
    private static final int DEFAULT_SKIN_DURATION = 15;
    private static final String TAG = "SplashVideoInfo";
    private Context mContext;
    private Rect mRect;
    private IVideoStore mStore;
    private IVideoStrategy mStrategy;
    private Uri mUri;

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public int getSkipStartOffset() {
        return 0;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isLandscape() {
        return true;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipAlwaysShow() {
        return false;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipEnable() {
        return true;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isSkipTvEnable() {
        return false;
    }

    public SplashVideoInfo(Context context, IVideoStrategy iVideoStrategy, IVideoStore iVideoStore) {
        this.mContext = context;
        this.mStore = iVideoStore;
        this.mStrategy = iVideoStrategy;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public Uri getVideoUri() {
        if (this.mUri == null) {
            this.mUri = this.mStore.getVideoUri(this.mContext);
        }
        return this.mUri;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public String getVideoPath() {
        return this.mStore.getVideoPath(this.mContext);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public Rect getVideoRect() {
        if (this.mRect == null) {
            this.mRect = getScreenRect();
        }
        return this.mRect;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public boolean isCanPlay() {
        return this.mStrategy.isCanPlay(this.mContext);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public int getSkipDuration() {
        return this.mStore.isPlayed(this.mContext) ? 0 : 15;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoInfo
    public String getSkipUrl() {
        return this.mStore.getSkipUrl(this.mContext);
    }

    private Rect getScreenRect() {
        Rect rect = new Rect();
        rect.left = 0;
        rect.right = UIManager.getScreenWidth();
        rect.top = 0;
        rect.bottom = UIManager.getScreenHeight();
        return rect;
    }
}
