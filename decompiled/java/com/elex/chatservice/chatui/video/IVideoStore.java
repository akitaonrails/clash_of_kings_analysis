package com.elex.chatservice.chatui.video;

import android.content.Context;
import android.net.Uri;
import android.util.Pair;

/* JADX INFO: loaded from: classes.dex */
public interface IVideoStore {
    void download(Context context, String str, String str2);

    int getPlayCallCount(Context context);

    int getPlayCount(Context context);

    int getPlayDayCount(Context context);

    Pair<Integer, Integer> getPlayInterval(Context context);

    long getPlayPreviousTime(Context context);

    String getPrefix(String str);

    String getSkipUrl(Context context);

    String getVideoPath(Context context);

    Uri getVideoUri(Context context);

    boolean isEnable(Context context);

    boolean isEnable(Context context, boolean z);

    boolean isPlayed(Context context);

    boolean isPlayed(Context context, boolean z);

    void setEnable(Context context, boolean z);

    void setPlayCallCount(Context context, int i);

    void setPlayCount(Context context, int i);

    void setPlayDayCount(Context context, int i);

    void setPlayInterval(Context context, int i, int i2);

    void setPlayPreviousTime(Context context, long j);

    void setPlayed(Context context, boolean z);

    void setSkipUrl(Context context, String str);

    void setVideoPath(Context context, String str);

    void setVideoUri(Context context, Uri uri);
}
