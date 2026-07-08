package com.elex.chatservice.model.mail.battle;

/* JADX INFO: loaded from: classes3.dex */
public class SkillParams {
    private long actTime;
    private long endTime;
    private String ownerId;
    private int param1;
    private int param2;
    private String skillId;
    private long startTime;
    private int stat;
    private String uuid;

    public long getStartTime() {
        return this.startTime;
    }

    public void setStartTime(long j) {
        this.startTime = j;
    }

    public String getOwnerId() {
        return this.ownerId;
    }

    public void setOwnerId(String str) {
        this.ownerId = str;
    }

    public String getUuid() {
        return this.uuid;
    }

    public void setUuid(String str) {
        this.uuid = str;
    }

    public String getSkillId() {
        return this.skillId;
    }

    public void setSkillId(String str) {
        this.skillId = str;
    }

    public long getEndTime() {
        return this.endTime;
    }

    public void setEndTime(long j) {
        this.endTime = j;
    }

    public int getStat() {
        return this.stat;
    }

    public void setStat(int i) {
        this.stat = i;
    }

    public long getActTime() {
        return this.actTime;
    }

    public void setActTime(long j) {
        this.actTime = j;
    }

    public int getParam1() {
        return this.param1;
    }

    public void setParam1(int i) {
        this.param1 = i;
    }

    public int getParam2() {
        return this.param2;
    }

    public void setParam2(int i) {
        this.param2 = i;
    }
}
