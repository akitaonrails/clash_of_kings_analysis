package com.elex.ecg.chatui.widget;

import android.app.Activity;
import android.content.Context;
import android.graphics.drawable.ColorDrawable;
import android.os.CountDownTimer;
import android.os.Handler;
import android.os.Message;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.ViewParent;
import android.view.Window;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ConfigManager;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.manager.PermissionManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.voice.VoicePlayer;
import com.elex.ecg.chatui.voice.VoiceRecord;
import pub.devrel.easypermissions.EasyPermissions;
import skin.support.widget.SkinCompatTextView;

/* JADX INFO: loaded from: classes3.dex */
public class VoiceRecordView extends SkinCompatTextView {
    private static final int MAX_VOLUME = 7;
    private static final String TAG = "VoiceRecordView";
    private static final int WHAT_CANCEL_RECORD = 1;
    private static final int WHAT_RECORD_TIMEOUT = 3;
    private static final int WHAT_START_RECORD = 0;
    private static final int WHAT_STOP_RECORD = 2;
    private static final int WHAT_VOLUME_UPDATE = 4;
    private boolean mCancel;
    private int mCountDown;
    private CountDownTimer mCountDownTimer;
    private Handler mHandler;
    private VoiceRecordListener mListener;
    private int mMaxDuration;
    private boolean mTimeout;
    private Runnable mTimer;
    private VoiceDialog mVoiceDialog;
    private VoiceRecord mVoiceRecord;

    public interface VoiceRecordListener {
        void onRecordCancel();

        void onRecordFinish(String str, int i);
    }

    public VoiceRecordView(Context context) {
        super(context);
        this.mCancel = false;
        this.mTimeout = false;
        this.mTimer = new Runnable() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.1
            @Override // java.lang.Runnable
            public void run() {
                VoiceRecordView.this.mCountDownTimer.start();
            }
        };
        this.mHandler = new Handler() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                int i = message.what;
                if (i == 0) {
                    VoiceRecordView.this.startRecord();
                    return;
                }
                if (i == 1) {
                    VoiceRecordView.this.cancelRecord();
                    return;
                }
                if (i == 2) {
                    VoiceRecordView.this.stopRecord();
                } else if (i == 3) {
                    VoiceRecordView.this.onRecordTimeout();
                } else {
                    if (i != 4) {
                        return;
                    }
                    VoiceRecordView.this.updateVolume();
                }
            }
        };
        init();
    }

    public VoiceRecordView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mCancel = false;
        this.mTimeout = false;
        this.mTimer = new Runnable() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.1
            @Override // java.lang.Runnable
            public void run() {
                VoiceRecordView.this.mCountDownTimer.start();
            }
        };
        this.mHandler = new Handler() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                int i = message.what;
                if (i == 0) {
                    VoiceRecordView.this.startRecord();
                    return;
                }
                if (i == 1) {
                    VoiceRecordView.this.cancelRecord();
                    return;
                }
                if (i == 2) {
                    VoiceRecordView.this.stopRecord();
                } else if (i == 3) {
                    VoiceRecordView.this.onRecordTimeout();
                } else {
                    if (i != 4) {
                        return;
                    }
                    VoiceRecordView.this.updateVolume();
                }
            }
        };
        init();
    }

    public VoiceRecordView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mCancel = false;
        this.mTimeout = false;
        this.mTimer = new Runnable() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.1
            @Override // java.lang.Runnable
            public void run() {
                VoiceRecordView.this.mCountDownTimer.start();
            }
        };
        this.mHandler = new Handler() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                int i2 = message.what;
                if (i2 == 0) {
                    VoiceRecordView.this.startRecord();
                    return;
                }
                if (i2 == 1) {
                    VoiceRecordView.this.cancelRecord();
                    return;
                }
                if (i2 == 2) {
                    VoiceRecordView.this.stopRecord();
                } else if (i2 == 3) {
                    VoiceRecordView.this.onRecordTimeout();
                } else {
                    if (i2 != 4) {
                        return;
                    }
                    VoiceRecordView.this.updateVolume();
                }
            }
        };
        init();
    }

    private void init() {
        int voiceCountDown = ConfigManager.getInstance().getChatSetting().getVoiceCountDown();
        int voiceMaxDuration = ConfigManager.getInstance().getChatSetting().getVoiceMaxDuration();
        if (voiceCountDown <= 0) {
            voiceCountDown = 10;
        }
        this.mCountDown = voiceCountDown;
        if (voiceMaxDuration <= 0) {
            voiceMaxDuration = 60;
        }
        this.mMaxDuration = voiceMaxDuration;
        this.mCountDownTimer = new CountDownTimer((this.mCountDown * 1000) + 50, 1000L) { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.3
            @Override // android.os.CountDownTimer
            public void onTick(long j) {
                StringBuilder sb = new StringBuilder("onTick:");
                int i = (int) (j / 1000);
                sb.append(i);
                SDKLog.d(VoiceRecordView.TAG, sb.toString());
                VoiceRecordView.this.onCountDownInterval(i);
            }

            @Override // android.os.CountDownTimer
            public void onFinish() {
                VoiceRecordView.this.mHandler.sendEmptyMessage(3);
            }
        };
        this.mVoiceRecord = new VoiceRecord();
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        setText(LanguageManager.getLangKey(LanguageKey.KEY_KEEP_TALK));
        this.mVoiceRecord.setVoiceRecordListener(new VoiceRecord.VoiceRecordListener() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.4
            @Override // com.elex.ecg.chatui.voice.VoiceRecord.VoiceRecordListener
            public void onRecordFinish(String str, long j, boolean z) {
                VoiceRecordView.this.onVoiceRecordFinish(str, j, z);
            }
        });
    }

    @Override // android.widget.TextView, android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        int action = motionEvent.getAction();
        if (action == 0) {
            this.mCancel = false;
            this.mTimeout = false;
            this.mHandler.sendEmptyMessage(0);
            return true;
        }
        if (action != 1) {
            if (action == 2) {
                int x = (int) motionEvent.getX();
                int y = (int) motionEvent.getY();
                this.mCancel = x < 0 || x >= getWidth() || y < 0 || y >= getHeight();
                ViewParent parent = getParent();
                if (parent != null) {
                    parent.requestDisallowInterceptTouchEvent(true);
                }
                return true;
            }
            if (action != 3) {
                return super.onTouchEvent(motionEvent);
            }
        }
        if (this.mCancel) {
            this.mHandler.sendEmptyMessage(1);
        } else if (!this.mTimeout) {
            this.mHandler.sendEmptyMessage(2);
        }
        return true;
    }

    public void showVoice() {
        setText(LanguageManager.getLangKey(LanguageKey.KEY_KEEP_TALK));
        setVisibility(0);
    }

    public void hideVoice() {
        setVisibility(8);
        setText(LanguageManager.getLangKey(LanguageKey.KEY_END_RELEASE));
    }

    public void setVoiceRecordListener(VoiceRecordListener voiceRecordListener) {
        this.mListener = voiceRecordListener;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void startRecord() {
        Activity activity;
        SDKLog.d(TAG, "startRecord");
        Context context = getContext();
        if (!(context instanceof Activity) || (activity = (Activity) context) == null || activity.isFinishing()) {
            return;
        }
        if (EasyPermissions.hasPermissions(activity, PermissionManager.VOICE_PERMISSION)) {
            startRecordInterval();
        } else {
            EasyPermissions.requestPermissions(activity, LanguageManager.getLangKey(LanguageKey.KEY_VOICE_PERMISSION_TIP), 10001, PermissionManager.VOICE_PERMISSION);
        }
        VoicePlayer.getInstance().onPause();
    }

    private void startRecordInterval() {
        showVoiceDialog();
        updateVolume();
        setText(LanguageManager.getLangKey(LanguageKey.KEY_END_RELEASE));
        this.mVoiceRecord.startRecord(getContext());
        startCountDownTimer();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void cancelRecord() {
        SDKLog.d(TAG, "cancelRecord");
        stopCountDownTimer();
        stopUpdateVolume();
        hideVoiceDialog();
        setText(LanguageManager.getLangKey(LanguageKey.KEY_KEEP_TALK));
        this.mVoiceRecord.cancelRecord();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopRecord() {
        SDKLog.d(TAG, "stopRecord");
        stopCountDownTimer();
        stopUpdateVolume();
        setText(LanguageManager.getLangKey(LanguageKey.KEY_KEEP_TALK));
        this.mVoiceRecord.stopRecord(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onRecordTimeout() {
        VoiceDialog voiceDialog = this.mVoiceDialog;
        if (voiceDialog != null) {
            voiceDialog.showLongTip();
        }
        stopUpdateVolume();
        setText(LanguageManager.getLangKey(LanguageKey.KEY_KEEP_TALK));
        this.mVoiceRecord.stopRecord(true);
        this.mTimeout = true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onVoiceRecordFinish(String str, long j, boolean z) {
        if (checkVoiceDuration(j)) {
            if (z) {
                hideVoiceDialogDelayed(1000L);
            } else {
                hideVoiceDialog();
            }
            VoiceRecordListener voiceRecordListener = this.mListener;
            if (voiceRecordListener != null) {
                voiceRecordListener.onRecordFinish(str, ((int) j) / 1000);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateVolume() {
        int voiceLevel = this.mVoiceRecord.getVoiceLevel(7);
        VoiceDialog voiceDialog = this.mVoiceDialog;
        if (voiceDialog != null) {
            voiceDialog.updateVoiceVolume(voiceLevel);
        }
        this.mHandler.sendEmptyMessageDelayed(4, 100L);
    }

    private void stopUpdateVolume() {
        this.mHandler.removeMessages(4);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onCountDownInterval(int i) {
        this.mHandler.removeMessages(4);
        VoiceDialog voiceDialog = this.mVoiceDialog;
        if (voiceDialog != null) {
            voiceDialog.showCountdown(i);
        }
    }

    private boolean checkVoiceDuration(long j) {
        SDKLog.d(TAG, "duration:" + j);
        if (j > 1000) {
            return true;
        }
        VoiceDialog voiceDialog = this.mVoiceDialog;
        if (voiceDialog != null) {
            voiceDialog.showShortTip();
        }
        hideVoiceDialogDelayed(1000L);
        return false;
    }

    private void showVoiceDialog() {
        VoiceDialog voiceDialog = new VoiceDialog(getContext(), R.style.EcgVoiceDialog);
        this.mVoiceDialog = voiceDialog;
        Window window = voiceDialog.getWindow();
        window.requestFeature(1);
        window.setBackgroundDrawable(new ColorDrawable(0));
        window.setLayout(-2, -2);
        this.mVoiceDialog.showVoice();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideVoiceDialog() {
        try {
            if (this.mVoiceDialog != null) {
                if (getContext() != null && (getContext() instanceof Activity) && ((Activity) getContext()).isFinishing()) {
                    return;
                }
                this.mVoiceDialog.dismiss();
                this.mVoiceDialog = null;
            }
        } catch (Exception unused) {
        }
    }

    private void hideVoiceDialogDelayed(long j) {
        postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.widget.VoiceRecordView.5
            @Override // java.lang.Runnable
            public void run() {
                VoiceRecordView.this.hideVoiceDialog();
            }
        }, j);
    }

    private void startCountDownTimer() {
        this.mHandler.postDelayed(this.mTimer, (this.mMaxDuration - this.mCountDown) * 1000);
    }

    private void stopCountDownTimer() {
        this.mHandler.removeCallbacks(this.mTimer);
        CountDownTimer countDownTimer = this.mCountDownTimer;
        if (countDownTimer != null) {
            countDownTimer.cancel();
        }
    }
}
