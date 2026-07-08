package com.elex.chatservice.view.video;

import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.util.LogUtil;

/* JADX INFO: loaded from: classes3.dex */
public class VideoDot {
    private static final String TAG = "VideoDot";
    private boolean mDot = false;
    private long mStartTime = -1;
    private long mReadyTime = -1;
    private long mPlayTime = -1;

    public void init() {
        if (this.mDot) {
            return;
        }
        this.mDot = true;
        this.mStartTime = System.currentTimeMillis();
        this.mReadyTime = -1L;
        this.mPlayTime = -1L;
        LogUtil.printVariablesWithFuctionName(2, TAG, "mStartTime:" + this.mStartTime);
    }

    public void onReady() {
        LogUtil.printVariablesWithFuctionName(2, TAG, "onReady");
        if (this.mReadyTime < 0) {
            this.mReadyTime = System.currentTimeMillis();
            LogUtil.printVariablesWithFuctionName(2, TAG, "onReady mReadyTime:" + this.mReadyTime);
        }
    }

    public void onPlay() {
        LogUtil.printVariablesWithFuctionName(2, TAG, "onPlay");
        if (this.mPlayTime < 0) {
            this.mPlayTime = System.currentTimeMillis();
            LogUtil.printVariablesWithFuctionName(2, TAG, "onPlay mPlayTime:" + this.mPlayTime);
        }
    }

    public void dot() {
        long j;
        if (this.mDot) {
            long jCurrentTimeMillis = System.currentTimeMillis();
            long j2 = this.mReadyTime;
            if (j2 > 0) {
                j = (j2 - this.mStartTime) / 1000;
            } else {
                j = (jCurrentTimeMillis - this.mStartTime) / 1000;
            }
            long j3 = this.mPlayTime;
            long j4 = j3 > 0 ? (j3 - this.mStartTime) / 1000 : 0L;
            LogUtil.printVariablesWithFuctionName(2, TAG, "dot readyTime:" + j + ", playTime:" + j4);
            JniController.getInstance().excuteJNIMethod("setPlayVideoDotTime", new Object[]{Long.valueOf(j), Long.valueOf(j4)});
        } else {
            LogUtil.printVariablesWithFuctionName(2, TAG, "Not dot");
        }
        this.mDot = false;
        this.mStartTime = -1L;
        this.mReadyTime = -1L;
        this.mPlayTime = -1L;
    }
}
