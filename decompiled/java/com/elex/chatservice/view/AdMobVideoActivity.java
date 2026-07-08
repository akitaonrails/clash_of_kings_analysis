package com.elex.chatservice.view;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.video.impl.AdMobInfo;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.view.video.AdMobVideoFloatView;
import com.elex.chatservice.view.video.VideoPlayListener;
import java.io.File;
import java.util.Timer;
import java.util.TimerTask;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes3.dex */
public final class AdMobVideoActivity extends Activity implements VideoPlayListener {
    private static final String AD_MOB_PATH = "ad_mob_video_path";
    private static final String AD_MOB_URL = "ad_mob_video_url";
    private static final int COUNT_DOWN = 1;
    private static final int COUNT_DOWN_LOCAL = 2;
    private static final Pattern SPACE_REMOVAL = Pattern.compile("duration=[\\d]+");
    private static final String TAG = "AdMobVideoActivity";
    private boolean mAdMobComplete;
    private AdMobInfo mAdMobInfo;
    private String mAdMobPath;
    private boolean mAdMobStart;
    private String mAdMobUrl;
    private int mDuration;
    private Handler mHandler = new Handler() { // from class: com.elex.chatservice.view.AdMobVideoActivity.1
        @Override // android.os.Handler
        public void handleMessage(Message message) {
            super.handleMessage(message);
            if (message.what == 1) {
                AdMobVideoActivity.this.refreshDuration();
            } else if (message.what == 2) {
                AdMobVideoActivity.this.refreshLocalDuration(message.arg1);
            }
        }
    };
    private int mLocalDuration;
    private Timer mTimer;
    private TimerTask mTimerTask;
    private AdMobVideoFloatView mVideoView;

    static /* synthetic */ int access$710(AdMobVideoActivity adMobVideoActivity) {
        int i = adMobVideoActivity.mLocalDuration;
        adMobVideoActivity.mLocalDuration = i - 1;
        return i;
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        initVideoInfo(bundle);
        AdMobInfo adMobInfo = this.mAdMobInfo;
        setRequestedOrientation((adMobInfo == null || !adMobInfo.isLandscape()) ? 1 : 0);
        setContentView(R.layout.chat_ui_ad_mob_video);
        playAdMobVideo();
    }

    private void initVideoInfo(Bundle bundle) {
        if (bundle == null) {
            this.mAdMobUrl = getIntent().getStringExtra(AD_MOB_URL);
            this.mAdMobPath = getIntent().getStringExtra(AD_MOB_PATH);
        } else {
            this.mAdMobUrl = bundle.getString(AD_MOB_URL);
            this.mAdMobPath = bundle.getString(AD_MOB_PATH);
        }
        if (TextUtils.isEmpty(this.mAdMobUrl)) {
            SDKLog.d(TAG, "adMob url is null.");
            finish();
        }
        SDKLog.d(TAG, "adMobUrl:" + this.mAdMobUrl + ", adMobPath" + this.mAdMobPath);
        this.mAdMobInfo = AdMobInfo.parse(this.mAdMobUrl);
    }

    private void playAdMobVideo() {
        AdMobVideoFloatView adMobVideoFloatView = (AdMobVideoFloatView) findViewById(R.id.ad_mob_video_layout);
        this.mVideoView = adMobVideoFloatView;
        adMobVideoFloatView.setListener(this);
        this.mVideoView.setOnCloseListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.AdMobVideoActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (!AdMobVideoActivity.this.mAdMobComplete) {
                    AdMobVideoActivity.this.showDialog();
                } else {
                    AdMobVideoActivity.this.finish();
                }
            }
        });
        try {
            if (!TextUtils.isEmpty(this.mAdMobPath) && new File(this.mAdMobPath).exists()) {
                this.mVideoView.setVideoURI(this.mAdMobPath);
            } else {
                this.mVideoView.setVideoURI(this.mAdMobUrl);
            }
            this.mVideoView.playVideo();
            if (SwitchManager.isEnable(Constant.CHAT_GAME_REWARD_VIDEO)) {
                this.mAdMobStart = true;
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "playAdMobVideo err:", e);
        }
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString(AD_MOB_URL, this.mAdMobUrl);
        bundle.putString(AD_MOB_PATH, this.mAdMobPath);
    }

    @Override // android.app.Activity
    protected void onResume() {
        SDKLog.d(TAG, "onResume");
        super.onResume();
        resumeAdMob();
        startCountTimer();
    }

    @Override // android.app.Activity
    protected void onPause() {
        SDKLog.d(TAG, "onPause");
        super.onPause();
        pauseAdMob();
        stopCountTimer();
    }

    @Override // android.app.Activity
    public void onBackPressed() {
        if (this.mAdMobComplete) {
            super.onBackPressed();
        } else {
            showDialog();
        }
    }

    @Override // android.app.Activity
    public void finish() {
        super.finish();
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        stopCountTimer();
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayPrepared() {
        SDKLog.d(TAG, "onPlayPrepared");
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStart() {
        SDKLog.d(TAG, "onPlayStart");
        if (SwitchManager.isDisable(Constant.CHAT_GAME_REWARD_VIDEO)) {
            this.mAdMobStart = true;
            startCountTimer();
        }
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStop() {
        SDKLog.d(TAG, "onPlayStop");
        finish();
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayComplete() {
        SDKLog.d(TAG, "onPlayComplete");
        if (SwitchManager.isDisable(Constant.CHAT_GAME_REWARD_VIDEO)) {
            this.mAdMobComplete = true;
            refreshDuration();
            notifyGameResult(1);
        }
        stopCountTimer();
    }

    @Override // com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayError() {
        SDKLog.d(TAG, "onPlayError");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void notifyGameResult(final int i) {
        ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.view.AdMobVideoActivity.3
            @Override // java.lang.Runnable
            public void run() {
                ECGNativeJniAdapter.playInsideRewerdVideoFinishCallBack(i, 0);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void resumeAdMob() {
        AdMobVideoFloatView adMobVideoFloatView = this.mVideoView;
        if (adMobVideoFloatView != null) {
            adMobVideoFloatView.onResume();
        }
    }

    private void pauseAdMob() {
        AdMobVideoFloatView adMobVideoFloatView = this.mVideoView;
        if (adMobVideoFloatView != null) {
            adMobVideoFloatView.onPause();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showDialog() {
        if (this.mVideoView == null || this.mAdMobComplete || isFinishing()) {
            return;
        }
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setCancelable(false);
        builder.setMessage(LanguageManager.getLangByKey(LanguageKeys.KEY_AD_MOB_TIP));
        builder.setNegativeButton(LanguageManager.getLangByKey(LanguageKeys.KEY_AD_MOB_CANCEL), new DialogInterface.OnClickListener() { // from class: com.elex.chatservice.view.AdMobVideoActivity.4
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                SDKLog.d(AdMobVideoActivity.TAG, "negative click");
                AdMobVideoActivity.this.resumeAdMob();
            }
        });
        builder.setNeutralButton(LanguageManager.getLangByKey(LanguageKeys.KEY_AD_MOB_EXIT), new DialogInterface.OnClickListener() { // from class: com.elex.chatservice.view.AdMobVideoActivity.5
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                SDKLog.d(AdMobVideoActivity.TAG, "neutral click");
                if (!AdMobVideoActivity.this.mAdMobComplete) {
                    AdMobVideoActivity.this.notifyGameResult(0);
                }
                AdMobVideoActivity.this.finish();
            }
        });
        builder.show();
        pauseAdMob();
    }

    private int getDuration() {
        if (SwitchManager.isEnable(Constant.CHAT_GAME_REWARD_VIDEO)) {
            return getLocalDuration();
        }
        AdMobVideoFloatView adMobVideoFloatView = this.mVideoView;
        if (adMobVideoFloatView != null) {
            return adMobVideoFloatView.getDuration() / 1000;
        }
        return -1;
    }

    private int getCurrentPosition() {
        if (SwitchManager.isEnable(Constant.CHAT_GAME_REWARD_VIDEO)) {
            return this.mLocalDuration;
        }
        if (this.mVideoView != null) {
            return (int) Math.floor(r0.getCurrentPosition() / 1000);
        }
        return -1;
    }

    private int getCountDownDuration() {
        int duration = getDuration();
        int currentPosition = getCurrentPosition();
        SDKLog.d(TAG, "getCountDownDuration duration:" + duration + ", currentPosition:" + currentPosition);
        if (duration > currentPosition) {
            return duration - currentPosition;
        }
        return 0;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshDuration() {
        SDKLog.d(TAG, "refreshDuration duration:" + this.mDuration);
        if (this.mAdMobStart && !this.mAdMobComplete) {
            int countDownDuration = getCountDownDuration();
            this.mDuration = countDownDuration;
            AdMobVideoFloatView adMobVideoFloatView = this.mVideoView;
            if (adMobVideoFloatView != null) {
                adMobVideoFloatView.setDuration(countDownDuration);
                return;
            }
            return;
        }
        this.mVideoView.setDuration(-1);
    }

    public void startCountTimer() {
        stopCountTimer();
        if (this.mAdMobStart) {
            this.mDuration = getCountDownDuration();
            if (SwitchManager.isEnable(Constant.CHAT_GAME_REWARD_VIDEO)) {
                startLocalTimer(this.mDuration);
            } else {
                startVideoTimer(this.mDuration);
            }
        }
    }

    private void startVideoTimer(int i) {
        if (i >= 0) {
            this.mTimerTask = new TimerTask() { // from class: com.elex.chatservice.view.AdMobVideoActivity.6
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    AdMobVideoActivity.this.mHandler.sendEmptyMessage(1);
                }
            };
            Timer timer = new Timer(ThreadFactoryUtils.timerName("AdMobVideoActivity-Video"));
            this.mTimer = timer;
            timer.schedule(this.mTimerTask, 0L, 200L);
        }
        refreshDuration();
    }

    private void stopCountTimer() {
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.cancel();
        }
        TimerTask timerTask = this.mTimerTask;
        if (timerTask != null) {
            timerTask.cancel();
        }
    }

    private void startLocalTimer(int i) {
        if (i >= 0) {
            this.mLocalDuration = i;
            this.mTimerTask = new TimerTask() { // from class: com.elex.chatservice.view.AdMobVideoActivity.7
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    AdMobVideoActivity.this.mHandler.sendMessage(AdMobVideoActivity.this.mHandler.obtainMessage(2, AdMobVideoActivity.access$710(AdMobVideoActivity.this), -1));
                }
            };
            Timer timer = new Timer(ThreadFactoryUtils.timerName("AdMobVideoActivity-Local"));
            this.mTimer = timer;
            timer.schedule(this.mTimerTask, 0L, 1000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshLocalDuration(int i) {
        SDKLog.d(TAG, "refreshLocalDuration duration:" + i);
        if (this.mAdMobStart && !this.mAdMobComplete) {
            AdMobVideoFloatView adMobVideoFloatView = this.mVideoView;
            if (adMobVideoFloatView != null) {
                adMobVideoFloatView.setDuration(i);
            }
        } else {
            this.mVideoView.setDuration(-1);
        }
        if (i == 0) {
            this.mAdMobComplete = true;
            notifyGameResult(1);
            stopCountTimer();
        }
    }

    private int getLocalDuration() {
        try {
            Matcher matcher = SPACE_REMOVAL.matcher(this.mAdMobUrl);
            if (matcher.find()) {
                return Integer.valueOf(matcher.group().split("=")[1]).intValue();
            }
            return 0;
        } catch (Exception unused) {
            return 0;
        }
    }

    public static void startActivity(Context context, String str, String str2) {
        try {
            if (!(context instanceof Activity)) {
                Log.d(TAG, "showActivity not support.");
            } else {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) AdMobVideoActivity.class);
                intent.putExtra(AD_MOB_URL, str);
                intent.putExtra(AD_MOB_PATH, str2);
                activity.startActivity(intent);
                activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
            }
        } catch (Exception e) {
            Log.e(TAG, "showActivity", e);
        }
    }
}
