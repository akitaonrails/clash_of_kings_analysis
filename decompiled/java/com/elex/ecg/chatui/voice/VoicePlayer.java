package com.elex.ecg.chatui.voice;

import android.content.Context;
import android.media.MediaPlayer;
import android.net.Uri;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.ecg.chatui.data.model.IMessage;
import java.io.File;

/* JADX INFO: loaded from: classes3.dex */
public class VoicePlayer implements MediaPlayer.OnCompletionListener, MediaPlayer.OnErrorListener {
    private static final String TAG = "VoicePlayer";
    private static volatile VoicePlayer sInstance;
    private Context mContext = UIManager.getContext();
    private OnPlayListener mListener;
    private IMessage mMessage;
    private MediaPlayer mPlayer;

    public interface OnPlayListener {
        void onPlayError();

        void onPlayFinish();
    }

    public static VoicePlayer getInstance() {
        if (sInstance == null) {
            synchronized (VoicePlayer.class) {
                if (sInstance == null) {
                    sInstance = new VoicePlayer();
                }
            }
        }
        return sInstance;
    }

    private VoicePlayer() {
    }

    public void playVoice(IMessage iMessage, OnPlayListener onPlayListener) {
        SDKLog.d(TAG, "playVoice");
        stopPreviousVoice();
        if (checkVoiceMessage(iMessage)) {
            this.mMessage = iMessage;
            this.mListener = onPlayListener;
            startVoice(onPlayListener);
        } else {
            SDKLog.d(TAG, "playVoice check failed!");
            if (onPlayListener != null) {
                onPlayListener.onPlayError();
            }
        }
    }

    private void stopPreviousVoice() {
        IMessage iMessage = this.mMessage;
        OnPlayListener onPlayListener = this.mListener;
        if (iMessage != null) {
            stopVoice();
            if (onPlayListener != null) {
                onPlayListener.onPlayFinish();
            }
        }
    }

    public boolean isPlaying(IMessage iMessage) {
        if (iMessage != null && iMessage == this.mMessage && iMessage.getLocalPath().equals(this.mMessage.getLocalPath())) {
            return isPlaying();
        }
        return false;
    }

    private void startVoice(OnPlayListener onPlayListener) {
        SDKLog.d(TAG, "startVoice");
        try {
            String localPath = this.mMessage.getLocalPath();
            if (TextUtils.isEmpty(localPath)) {
                throw new IllegalArgumentException("Source is null!");
            }
            MediaPlayer mediaPlayer = new MediaPlayer();
            this.mPlayer = mediaPlayer;
            mediaPlayer.setOnCompletionListener(this);
            this.mPlayer.setOnErrorListener(this);
            this.mPlayer.setDataSource(this.mContext, Uri.fromFile(new File(localPath)));
            this.mPlayer.setAudioStreamType(3);
            this.mPlayer.prepare();
            this.mPlayer.start();
            pauseGameMusic();
        } catch (Exception unused) {
            SDKLog.e(TAG, "prepare() failed");
            stopVoice();
            onPlayError(onPlayListener);
        }
    }

    public void stopVoice() {
        SDKLog.d(TAG, "stopVoice");
        stopMediaPlayer();
        this.mMessage = null;
        this.mListener = null;
        resumeGameMusic();
    }

    private void stopMediaPlayer() {
        MediaPlayer mediaPlayer = this.mPlayer;
        if (mediaPlayer != null) {
            if (mediaPlayer.isPlaying()) {
                this.mPlayer.stop();
            }
            this.mPlayer.reset();
            this.mPlayer.release();
            this.mPlayer = null;
        }
    }

    private boolean isPlaying() {
        MediaPlayer mediaPlayer = this.mPlayer;
        if (mediaPlayer != null) {
            return mediaPlayer.isPlaying();
        }
        return false;
    }

    public void onPause() {
        if (isPlaying()) {
            stopPreviousVoice();
        }
    }

    @Override // android.media.MediaPlayer.OnCompletionListener
    public void onCompletion(MediaPlayer mediaPlayer) {
        SDKLog.i(TAG, "onCompletion");
        onPlayFinish(this.mListener);
        this.mMessage = null;
    }

    @Override // android.media.MediaPlayer.OnErrorListener
    public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
        SDKLog.i(TAG, "onError() what:" + i + ", extra:" + i2);
        onPlayError(this.mListener);
        this.mMessage = null;
        return true;
    }

    private void onPlayFinish(OnPlayListener onPlayListener) {
        if (onPlayListener != null) {
            onPlayListener.onPlayFinish();
        }
        resumeGameMusic();
    }

    private void onPlayError(OnPlayListener onPlayListener) {
        if (onPlayListener != null) {
            onPlayListener.onPlayFinish();
        }
        resumeGameMusic();
    }

    public static void resumeGameMusic() {
        try {
            Class.forName("org.cocos2dx.lib.Cocos2dxHelper").getMethod("resumeBackgroundMusic", null).invoke(null, null);
        } catch (Exception unused) {
        }
    }

    public static void pauseGameMusic() {
        try {
            Class.forName("org.cocos2dx.lib.Cocos2dxHelper").getMethod("pauseBackgroundMusic", null).invoke(null, null);
        } catch (Exception unused) {
        }
    }

    private boolean checkVoiceMessage(IMessage iMessage) {
        return iMessage != null && 5 == iMessage.getType() && !iMessage.isExpire() && iMessage.isValid();
    }
}
