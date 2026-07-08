package com.elex.chatservice.model;

/* JADX INFO: loaded from: classes3.dex */
public class SubedEmojEntity {
    private long endTime;
    private String groupId;

    public String getGroupId() {
        return this.groupId;
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }

    public long getEndTime() {
        return this.endTime;
    }

    public void setEndTime(long j) {
        this.endTime = j;
    }

    public SubedEmojEntity() {
    }

    public SubedEmojEntity(String str, long j) {
        this.groupId = str;
        this.endTime = j;
    }
}
