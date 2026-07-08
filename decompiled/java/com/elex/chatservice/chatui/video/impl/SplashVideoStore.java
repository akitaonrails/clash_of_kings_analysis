package com.elex.chatservice.chatui.video.impl;

import android.content.Context;
import android.net.Uri;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import com.elex.chatservice.util.MathUtil;

/* JADX INFO: loaded from: classes.dex */
public class SplashVideoStore extends BaseVideoStore {
    private static final String PREFIX = "splash_";

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public boolean isEnable(Context context) {
        return super.isEnable(context, true);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public void setVideoPath(Context context, String str) {
        super.setVideoPath(context, str);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public Uri getVideoUri(Context context) {
        return super.getVideoUri(context);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public String getPrefix(String str) {
        return PREFIX + str;
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void download(final Context context, final String str, final String str2) {
        if (context == null || TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            return;
        }
        SDKLog.d("BaseVideoStore", "download url:" + str + ", md5:" + str2);
        ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.chatui.video.impl.SplashVideoStore$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m309x3aedc50b(context, str, str2);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$download$0$com-elex-chatservice-chatui-video-impl-SplashVideoStore, reason: not valid java name */
    /* synthetic */ void m309x3aedc50b(Context context, String str, String str2) {
        downloadAsync(context, str, str2);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore
    protected String getVideoStoreName(String str) {
        return MathUtil.md5(str);
    }

    private Uri getRawUri(Context context, int i) {
        try {
            return Uri.parse("android.resource://" + context.getPackageName() + "/" + i);
        } catch (Exception e) {
            SDKLog.e("BaseVideoStore", "getRawUri err:" + e);
            return null;
        }
    }
}
