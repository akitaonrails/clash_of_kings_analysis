package com.elex.chatservice.chatui.video;

import android.app.Activity;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.video.impl.AdMobVideoStore;
import com.elex.chatservice.view.AdMobVideoActivity;

/* JADX INFO: loaded from: classes.dex */
public class AdMobManager {
    public static final String AD_MOB_URL = "https://asset.cok.chat/100001/video/presentation/name=COK-AD-02&width=1280&height=720&duration=21.mp4";
    private static final String TAG = "AdMobManager";

    public void downloadAdMobVideo(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        SDKLog.d(TAG, "downloadSplashVideo url:" + str);
        new AdMobVideoStore(str).download(UIManager.getContext(), str, null);
    }

    public void playAdMobVideo(final String str) {
        final Activity gameActivity = UIManager.getGameActivity();
        if (gameActivity == null || gameActivity.isFinishing()) {
            return;
        }
        gameActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.chatui.video.AdMobManager.1
            @Override // java.lang.Runnable
            public void run() {
                AdMobManager.this.playAdMobVideo(gameActivity, str);
            }
        });
    }

    public void playAdMobVideo(Activity activity, String str) {
        SDKLog.d(TAG, "playAdMobVideo");
        try {
            SDKLog.d(TAG, "playAdMobVideo url:" + str);
            if (TextUtils.isEmpty(str)) {
                return;
            }
            downloadAdMobVideo(str);
            String videoPath = new AdMobVideoStore(str).getVideoPath(activity);
            SDKLog.d(TAG, "playAdMobVideo adMobUrl:" + str + ", adMobPath:" + videoPath);
            AdMobVideoActivity.startActivity(activity, str, videoPath);
        } catch (Exception e) {
            SDKLog.e(TAG, "playSplashVideo err:", e);
        }
    }
}
