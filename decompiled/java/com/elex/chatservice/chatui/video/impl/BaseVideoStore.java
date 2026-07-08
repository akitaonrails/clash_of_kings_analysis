package com.elex.chatservice.chatui.video.impl;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Environment;
import android.text.TextUtils;
import android.util.Pair;
import com.elex.chatservice.chatui.file.FileMD5;
import com.elex.chatservice.chatui.http.DownloadManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.time.TimeHelper;
import com.elex.chatservice.chatui.video.IVideoStore;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.util.MathUtil;
import java.io.File;

/* JADX INFO: loaded from: classes.dex */
public abstract class BaseVideoStore implements IVideoStore {
    protected static final String TAG = "BaseVideoStore";
    private static final String VIDEO_ENABLE = "video_enable";
    private static final String VIDEO_FILE = "video_file";
    private static final String VIDEO_INTERVAL_TYPE = "video_play_interval_type";
    private static final String VIDEO_INTERVAL_VALUE = "video_play_interval_value";
    private static final String VIDEO_PLAYED = "video_played";
    private static final String VIDEO_PLAY_CALL_COUNT = "video_play_call_count";
    private static final String VIDEO_PLAY_COUNT = "video_play_count";
    private static final String VIDEO_PLAY_DAY_COUNT = "video_play_day_count";
    private static final String VIDEO_PLAY_PREVIOUS_TIME = "video_play_previous_time";
    private static final String VIDEO_SKIP_URL = "video_skip_url";
    private static final String VIDEO_STORE_DIR = "video";
    private static final String VIDEO_STORE_FILE = "chat_video_store_file";

    protected abstract String getVideoStoreName(String str);

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public boolean isEnable(Context context) {
        return isEnable(context, false);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public boolean isEnable(Context context, boolean z) {
        return getVideoSP(context).getBoolean(getPrefix(VIDEO_ENABLE), z);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setEnable(Context context, boolean z) {
        getVideoSP(context).edit().putBoolean(getPrefix(VIDEO_ENABLE), z).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public boolean isPlayed(Context context) {
        return isPlayed(context, false);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public boolean isPlayed(Context context, boolean z) {
        return getVideoSP(context).getBoolean(getPrefix(VIDEO_PLAYED), z);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayed(Context context, boolean z) {
        SharedPreferences videoSP = getVideoSP(context);
        SharedPreferences.Editor editorEdit = videoSP.edit();
        editorEdit.putBoolean(getPrefix(VIDEO_PLAYED), z);
        if (z) {
            editorEdit.putInt(getPrefix(VIDEO_PLAY_COUNT), videoSP.getInt(getPrefix(VIDEO_PLAY_COUNT), 0) + 1);
            int i = videoSP.getInt(getPrefix(VIDEO_PLAY_DAY_COUNT), 0);
            long j = videoSP.getLong(getPrefix(VIDEO_PLAY_PREVIOUS_TIME), 0L);
            long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
            editorEdit.putInt(getPrefix(VIDEO_PLAY_DAY_COUNT), TimeHelper.isSameDay(j, currentTimeMS) ? 1 + i : 1);
            editorEdit.putLong(getPrefix(VIDEO_PLAY_PREVIOUS_TIME), currentTimeMS).apply();
        }
        editorEdit.apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public int getPlayCallCount(Context context) {
        return getVideoSP(context).getInt(getPrefix(VIDEO_PLAY_CALL_COUNT), 0);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayCallCount(Context context, int i) {
        getVideoSP(context).edit().putInt(getPrefix(VIDEO_PLAY_CALL_COUNT), i).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public int getPlayCount(Context context) {
        return getVideoSP(context).getInt(getPrefix(VIDEO_PLAY_COUNT), 0);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayCount(Context context, int i) {
        getVideoSP(context).edit().putInt(getPrefix(VIDEO_PLAY_COUNT), i).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public int getPlayDayCount(Context context) {
        return getVideoSP(context).getInt(getPrefix(VIDEO_PLAY_DAY_COUNT), 0);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayDayCount(Context context, int i) {
        getVideoSP(context).edit().putInt(getPrefix(VIDEO_PLAY_DAY_COUNT), i).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public long getPlayPreviousTime(Context context) {
        return getVideoSP(context).getLong(getPrefix(VIDEO_PLAY_PREVIOUS_TIME), 0L);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayPreviousTime(Context context, long j) {
        getVideoSP(context).edit().putLong(getPrefix(VIDEO_PLAY_PREVIOUS_TIME), j).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setPlayInterval(Context context, int i, int i2) {
        SharedPreferences.Editor editorEdit = getVideoSP(context).edit();
        editorEdit.putInt(getPrefix(VIDEO_INTERVAL_TYPE), i);
        editorEdit.putInt(getPrefix(VIDEO_INTERVAL_VALUE), i2);
        editorEdit.apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public Pair<Integer, Integer> getPlayInterval(Context context) {
        SharedPreferences videoSP = getVideoSP(context);
        return Pair.create(Integer.valueOf(videoSP.getInt(getPrefix(VIDEO_INTERVAL_TYPE), 0)), Integer.valueOf(videoSP.getInt(getPrefix(VIDEO_INTERVAL_VALUE), 0)));
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setVideoPath(Context context, String str) {
        SharedPreferences videoSP = getVideoSP(context);
        String string = videoSP.getString(getPrefix(VIDEO_FILE), null);
        if (TextUtils.isEmpty(string) || !string.equals(str)) {
            videoSP.edit().putString(getPrefix(VIDEO_FILE), str).apply();
            resetPlayInfo(context);
        }
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public String getVideoPath(Context context) {
        return getVideoSP(context).getString(getPrefix(VIDEO_FILE), null);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setVideoUri(Context context, Uri uri) {
        setVideoPath(context, uri == null ? null : uri.toString());
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public void setSkipUrl(Context context, String str) {
        getVideoSP(context).edit().putString(getPrefix(VIDEO_SKIP_URL), str).apply();
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public String getSkipUrl(Context context) {
        return getVideoSP(context).getString(getPrefix(VIDEO_SKIP_URL), null);
    }

    @Override // com.elex.chatservice.chatui.video.IVideoStore
    public Uri getVideoUri(Context context) {
        String videoPath = getVideoPath(context);
        if (TextUtils.isEmpty(videoPath)) {
            return null;
        }
        return Uri.parse(videoPath);
    }

    private void resetPlayInfo(Context context) {
        SDKLog.d(TAG, "resetPlayInfo");
        SharedPreferences.Editor editorEdit = getVideoSP(context).edit();
        editorEdit.putInt(getPrefix(VIDEO_PLAY_CALL_COUNT), 0);
        editorEdit.putInt(getPrefix(VIDEO_PLAY_COUNT), 0);
        editorEdit.putInt(getPrefix(VIDEO_PLAY_DAY_COUNT), 0);
        editorEdit.putLong(getPrefix(VIDEO_PLAY_PREVIOUS_TIME), 0L);
        editorEdit.apply();
    }

    protected SharedPreferences getVideoSP(Context context) {
        return context.getSharedPreferences(VIDEO_STORE_FILE, 0);
    }

    protected void downloadAsync(final Context context, String str, String str2) {
        try {
            SDKLog.d(TAG, "downloadAsync url:" + str);
            if (TextUtils.isEmpty(str)) {
                return;
            }
            if (!isDownload(context, str, str2)) {
                SDKLog.d(TAG, "download url not need.");
                return;
            }
            String videoStoreDir = getVideoStoreDir(context);
            String videoStoreName = getVideoStoreName(str);
            final String str3 = videoStoreDir + "/" + videoStoreName;
            DownloadManager.getInstance().download(str, videoStoreDir, videoStoreName, new DownloadManager.Listener() { // from class: com.elex.chatservice.chatui.video.impl.BaseVideoStore.1
                @Override // com.elex.chatservice.chatui.http.DownloadManager.Listener
                public void onDownloadComplete() {
                    BaseVideoStore.this.setVideoPath(context, str3);
                    SDKLog.d(BaseVideoStore.TAG, "storeSplashVideoFile videoPath:" + str3);
                }

                @Override // com.elex.chatservice.chatui.http.DownloadManager.Listener
                public void onDownloadError() {
                    SDKLog.d(BaseVideoStore.TAG, "onDownloadError");
                }
            });
        } catch (Exception e) {
            SDKLog.e(TAG, "downloadAsync err:", e);
        }
    }

    protected boolean isDownload(Context context, String str, String str2) {
        if (context != null && !TextUtils.isEmpty(str)) {
            String videoPath = getVideoPath(context);
            if (TextUtils.isEmpty(videoPath)) {
                return true;
            }
            File file = new File(videoPath);
            if (!file.exists()) {
                return true;
            }
            String name = file.getName();
            if (TextUtils.isEmpty(name) || !name.equals(MathUtil.md5(str)) || !FileMD5.checkMD5(str2, file)) {
                return true;
            }
        }
        return false;
    }

    protected String getVideoStoreDir(Context context) {
        File file = new File(getCacheDir(context), getPrefix("video"));
        if (!file.exists()) {
            file.mkdirs();
        }
        return file.getAbsolutePath();
    }

    protected String getCacheDir(Context context) {
        File externalCacheDir;
        if (Environment.getExternalStorageState().equals("mounted") && (externalCacheDir = context.getExternalCacheDir()) != null && (externalCacheDir.exists() || externalCacheDir.mkdirs())) {
            return externalCacheDir.getAbsolutePath();
        }
        return context.getCacheDir().getAbsolutePath();
    }
}
