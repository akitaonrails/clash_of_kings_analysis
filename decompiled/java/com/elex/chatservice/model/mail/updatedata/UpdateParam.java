package com.elex.chatservice.model.mail.updatedata;

/* JADX INFO: loaded from: classes3.dex */
public class UpdateParam {
    private long mailLastUpdateTime;
    private int rewardStatus;
    private int saveFlag;
    private int status;
    private String uid;

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    public int getRewardStatus() {
        return this.rewardStatus;
    }

    public void setRewardStatus(int i) {
        this.rewardStatus = i;
    }

    public int getSaveFlag() {
        return this.saveFlag;
    }

    public void setSaveFlag(int i) {
        this.saveFlag = i;
    }

    public long getMailLastUpdateTime() {
        return this.mailLastUpdateTime;
    }

    public void setMailLastUpdateTime(long j) {
        this.mailLastUpdateTime = j;
    }
}
