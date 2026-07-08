package com.elex.chatservice.chatui.video.impl;

import android.content.Context;
import android.net.Uri;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import com.elex.chatservice.util.MathUtil;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.File;

/* JADX INFO: loaded from: classes.dex */
public class AdMobVideoStore extends BaseVideoStore {
    private static final String PREFIX = "ad_mob_";
    private String mUrl;

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public boolean isEnable(Context context) {
        return true;
    }

    public AdMobVideoStore(String str) {
        this.mUrl = str;
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public void setVideoPath(Context context, String str) {
        super.setVideoPath(context, str);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public Uri getVideoUri(Context context) {
        return super.getVideoUri(context);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore, com.elex.chatservice.chatui.video.IVideoStore
    public String getVideoPath(Context context) {
        return super.getVideoPath(context);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public String getPrefix(String str) {
        return PREFIX + str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + MathUtil.md5(this.mUrl);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void download(final Context context, final String str, final String str2) {
        if (context == null || TextUtils.isEmpty(str)) {
            return;
        }
        SDKLog.d("BaseVideoStore", "download url:" + str + ", md5:" + str2);
        ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.chatui.video.impl.AdMobVideoStore$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m308x8769fb05(context, str, str2);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$download$0$com-elex-chatservice-chatui-video-impl-AdMobVideoStore, reason: not valid java name */
    /* synthetic */ void m308x8769fb05(Context context, String str, String str2) {
        downloadAsync(context, str, str2);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore
    protected String getVideoStoreName(String str) {
        return MathUtil.md5(str);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoStore
    protected boolean isDownload(Context context, String str, String str2) {
        if (context == null || TextUtils.isEmpty(str)) {
            return false;
        }
        String videoPath = getVideoPath(context);
        if (TextUtils.isEmpty(videoPath)) {
            return true;
        }
        File file = new File(videoPath);
        if (!file.exists()) {
            return true;
        }
        if (TextUtils.isEmpty(file.getName())) {
            return true;
        }
        return !r2.equals(MathUtil.md5(str));
    }
}
