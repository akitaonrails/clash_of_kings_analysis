package org.cocos2dx.lib;

import android.content.Context;
import android.media.MediaPlayer;
import android.util.Log;

/* JADX INFO: loaded from: classes7.dex */
public class Cocos2dxMusic {
    private static final String TAG = "Cocos2dxMusic";
    private MediaPlayer mBackgroundMediaPlayer;
    private final Context mContext;
    private String mCurrentPath;
    private float mLeftVolume;
    private boolean mPaused;
    private float mRightVolume;
    private boolean mIsLoop = false;
    private boolean mManualPaused = false;

    public Cocos2dxMusic(Context context) {
        this.mContext = context;
        initData();
    }

    public void preloadBackgroundMusic(String str) {
        String str2 = this.mCurrentPath;
        if (str2 == null || !str2.equals(str)) {
            MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
            if (mediaPlayer != null) {
                mediaPlayer.release();
            }
            this.mBackgroundMediaPlayer = createMediaplayer(str);
            this.mCurrentPath = str;
        }
    }

    public void playBackgroundMusic(String str, boolean z) {
        String str2 = this.mCurrentPath;
        if (str2 == null) {
            this.mBackgroundMediaPlayer = createMediaplayer(str);
            this.mCurrentPath = str;
        } else if (!str2.equals(str)) {
            MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
            if (mediaPlayer != null) {
                mediaPlayer.release();
            }
            this.mBackgroundMediaPlayer = createMediaplayer(str);
            this.mCurrentPath = str;
        }
        MediaPlayer mediaPlayer2 = this.mBackgroundMediaPlayer;
        if (mediaPlayer2 == null) {
            Log.e(TAG, "playBackgroundMusic: background media player is null");
            return;
        }
        try {
            if (this.mPaused) {
                mediaPlayer2.seekTo(0);
                this.mBackgroundMediaPlayer.start();
            } else if (mediaPlayer2.isPlaying()) {
                this.mBackgroundMediaPlayer.seekTo(0);
            } else {
                this.mBackgroundMediaPlayer.start();
            }
            this.mBackgroundMediaPlayer.setLooping(z);
            this.mPaused = false;
            this.mIsLoop = z;
        } catch (Exception unused) {
            Log.e(TAG, "playBackgroundMusic: error state");
        }
    }

    public void stopBackgroundMusic() {
        MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
        if (mediaPlayer != null) {
            mediaPlayer.release();
            this.mBackgroundMediaPlayer = createMediaplayer(this.mCurrentPath);
            this.mPaused = false;
        }
    }

    public void pauseBackgroundMusic() {
        try {
            MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
            if (mediaPlayer == null || !mediaPlayer.isPlaying()) {
                return;
            }
            this.mBackgroundMediaPlayer.pause();
            this.mPaused = true;
            this.mManualPaused = true;
        } catch (Exception unused) {
            Log.e(TAG, "pauseBackgroundMusic: error ");
        }
    }

    public void resumeBackgroundMusic() {
        MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
        if (mediaPlayer == null || !this.mPaused) {
            return;
        }
        mediaPlayer.start();
        this.mPaused = false;
        this.mManualPaused = false;
    }

    public void rewindBackgroundMusic() {
        if (this.mBackgroundMediaPlayer != null) {
            playBackgroundMusic(this.mCurrentPath, this.mIsLoop);
        }
    }

    public boolean isBackgroundMusicPlaying() {
        MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
        if (mediaPlayer == null) {
            return false;
        }
        return mediaPlayer.isPlaying();
    }

    public void end() {
        MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
        if (mediaPlayer != null) {
            mediaPlayer.release();
        }
        initData();
    }

    public float getBackgroundVolume() {
        if (this.mBackgroundMediaPlayer != null) {
            return (this.mLeftVolume + this.mRightVolume) / 2.0f;
        }
        return 0.0f;
    }

    public void setBackgroundVolume(float f) {
        if (f < 0.0f) {
            f = 0.0f;
        }
        if (f > 1.0f) {
            f = 1.0f;
        }
        this.mRightVolume = f;
        this.mLeftVolume = f;
        MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
        if (mediaPlayer != null) {
            mediaPlayer.setVolume(f, f);
        }
    }

    public void onEnterBackground() {
        try {
            MediaPlayer mediaPlayer = this.mBackgroundMediaPlayer;
            if (mediaPlayer == null || !mediaPlayer.isPlaying()) {
                return;
            }
            this.mBackgroundMediaPlayer.pause();
            this.mPaused = true;
            Log.e(TAG, "onEnterBackground: true");
        } catch (Exception e) {
            Log.e(TAG, "onEnterBackground error: " + e.getMessage(), e);
        }
    }

    public void onEnterForeground() {
        MediaPlayer mediaPlayer;
        try {
            if (this.mManualPaused || (mediaPlayer = this.mBackgroundMediaPlayer) == null || !this.mPaused) {
                return;
            }
            mediaPlayer.start();
            this.mPaused = false;
            Log.e(TAG, "onEnterForeground: true");
        } catch (Exception e) {
            Log.e(TAG, "onEnterForeground error: " + e.getMessage(), e);
        }
    }

    private void initData() {
        this.mLeftVolume = 0.5f;
        this.mRightVolume = 0.5f;
        this.mBackgroundMediaPlayer = null;
        this.mPaused = false;
        this.mCurrentPath = null;
    }

    /* JADX WARN: Removed duplicated region for block: B:38:0x0091 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private android.media.MediaPlayer createMediaplayer(java.lang.String r11) throws java.lang.Throwable {
        /*
            r10 = this;
            java.lang.String r0 = "error: "
            android.media.MediaPlayer r7 = new android.media.MediaPlayer
            r7.<init>()
            r8 = 0
            java.lang.String r1 = "/"
            boolean r1 = r11.startsWith(r1)     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            if (r1 == 0) goto L21
            java.io.FileInputStream r1 = new java.io.FileInputStream     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            r1.<init>(r11)     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            java.io.FileDescriptor r11 = r1.getFD()     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            r7.setDataSource(r11)     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            r1.close()     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            r11 = r8
            goto L3b
        L21:
            android.content.Context r1 = r10.mContext     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            android.content.res.AssetManager r1 = r1.getAssets()     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            android.content.res.AssetFileDescriptor r11 = r1.openFd(r11)     // Catch: java.lang.Throwable -> L5f java.lang.Exception -> L61
            java.io.FileDescriptor r2 = r11.getFileDescriptor()     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            long r3 = r11.getStartOffset()     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            long r5 = r11.getLength()     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            r1 = r7
            r1.setDataSource(r2, r3, r5)     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
        L3b:
            r7.prepare()     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            float r1 = r10.mLeftVolume     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            float r2 = r10.mRightVolume     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            r7.setVolume(r1, r2)     // Catch: java.lang.Throwable -> L56 java.lang.Exception -> L5a
            if (r11 == 0) goto L8c
            r11.close()     // Catch: java.io.IOException -> L4b
            goto L8c
        L4b:
            r11 = move-exception
            java.lang.String r0 = org.cocos2dx.lib.Cocos2dxMusic.TAG
            java.lang.String r11 = r11.getMessage()
            com.elex.chatservice.chatui.log.SDKLog.e(r0, r11)
            goto L8c
        L56:
            r0 = move-exception
            r8 = r11
            r11 = r0
            goto L8f
        L5a:
            r1 = move-exception
            r9 = r1
            r1 = r11
            r11 = r9
            goto L63
        L5f:
            r11 = move-exception
            goto L8f
        L61:
            r11 = move-exception
            r1 = r8
        L63:
            r7.release()     // Catch: java.lang.Throwable -> L8d
            java.lang.String r2 = org.cocos2dx.lib.Cocos2dxMusic.TAG     // Catch: java.lang.Throwable -> L8d
            java.lang.StringBuilder r3 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L8d
            r3.<init>(r0)     // Catch: java.lang.Throwable -> L8d
            java.lang.String r0 = r11.getMessage()     // Catch: java.lang.Throwable -> L8d
            r3.append(r0)     // Catch: java.lang.Throwable -> L8d
            java.lang.String r0 = r3.toString()     // Catch: java.lang.Throwable -> L8d
            android.util.Log.e(r2, r0, r11)     // Catch: java.lang.Throwable -> L8d
            if (r1 == 0) goto L8b
            r1.close()     // Catch: java.io.IOException -> L81
            goto L8b
        L81:
            r11 = move-exception
            java.lang.String r0 = org.cocos2dx.lib.Cocos2dxMusic.TAG
            java.lang.String r11 = r11.getMessage()
            com.elex.chatservice.chatui.log.SDKLog.e(r0, r11)
        L8b:
            r7 = r8
        L8c:
            return r7
        L8d:
            r11 = move-exception
            r8 = r1
        L8f:
            if (r8 == 0) goto L9f
            r8.close()     // Catch: java.io.IOException -> L95
            goto L9f
        L95:
            r0 = move-exception
            java.lang.String r1 = org.cocos2dx.lib.Cocos2dxMusic.TAG
            java.lang.String r0 = r0.getMessage()
            com.elex.chatservice.chatui.log.SDKLog.e(r1, r0)
        L9f:
            throw r11
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.lib.Cocos2dxMusic.createMediaplayer(java.lang.String):android.media.MediaPlayer");
    }
}
