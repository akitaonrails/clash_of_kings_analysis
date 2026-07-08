package com.elex.ecg.chatui.voice;

import android.content.Context;
import android.media.MediaRecorder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatFileManager;
import java.io.File;
import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public class VoiceRecord implements MediaRecorder.OnErrorListener {
    private static final String TAG = "VoiceRecord";
    private String mCurrentVoicePath;
    private VoiceRecordListener mListener;
    private MediaRecorder mMediaRecorder;
    private long mStartTime;

    public interface VoiceRecordListener {
        void onRecordFinish(String str, long j, boolean z);
    }

    @Override // android.media.MediaRecorder.OnErrorListener
    public void onError(MediaRecorder mediaRecorder, int i, int i2) {
    }

    public void setVoiceRecordListener(VoiceRecordListener voiceRecordListener) {
        this.mListener = voiceRecordListener;
    }

    public void startRecord(Context context) {
        try {
            release();
            VoicePlayer.pauseGameMusic();
            this.mStartTime = System.currentTimeMillis();
            this.mCurrentVoicePath = ChatFileManager.getVoiceOutPath(context.getApplicationContext());
            MediaRecorder mediaRecorderCreate = create();
            this.mMediaRecorder = mediaRecorderCreate;
            mediaRecorderCreate.prepare();
            this.mMediaRecorder.start();
        } catch (IOException e) {
            SDKLog.d(TAG, "prepareMediaRecorder err:", e);
            this.mStartTime = -1L;
            VoicePlayer.resumeGameMusic();
        }
    }

    public void stopRecord(boolean z) {
        String str = this.mCurrentVoicePath;
        long jCurrentTimeMillis = System.currentTimeMillis() - this.mStartTime;
        release();
        VoiceRecordListener voiceRecordListener = this.mListener;
        if (voiceRecordListener != null) {
            voiceRecordListener.onRecordFinish(str, jCurrentTimeMillis, z);
        }
        VoicePlayer.resumeGameMusic();
    }

    public void cancelRecord() {
        release();
        clear();
        VoicePlayer.resumeGameMusic();
    }

    private MediaRecorder create() {
        MediaRecorder mediaRecorder = new MediaRecorder();
        mediaRecorder.setOutputFile(this.mCurrentVoicePath);
        mediaRecorder.setAudioSource(1);
        mediaRecorder.setOutputFormat(6);
        mediaRecorder.setAudioEncoder(3);
        return mediaRecorder;
    }

    public void release() {
        MediaRecorder mediaRecorder = this.mMediaRecorder;
        if (mediaRecorder != null) {
            mediaRecorder.release();
            this.mMediaRecorder = null;
        }
        this.mStartTime = -1L;
    }

    public long getDuration() {
        if (this.mStartTime < 0) {
            return 0L;
        }
        return System.currentTimeMillis() - this.mStartTime;
    }

    public int getVoiceLevel(int i) {
        try {
            MediaRecorder mediaRecorder = this.mMediaRecorder;
            if (mediaRecorder != null) {
                return ((i * mediaRecorder.getMaxAmplitude()) / 32768) + 1;
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "getVoiceLevel err:", e);
        }
        return 1;
    }

    private void clear() {
        if (this.mCurrentVoicePath != null) {
            new File(this.mCurrentVoicePath).delete();
            this.mCurrentVoicePath = null;
        }
    }
}
