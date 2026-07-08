package com.elex.chatservice.model.mail.monster;

/* JADX INFO: loaded from: classes3.dex */
public class DefParams {
    private int dead;
    private String id;
    private int mLevel;
    private int mchp;
    private int mmhp;
    private long powerLost;

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public int getMmhp() {
        return this.mmhp;
    }

    public void setMmhp(int i) {
        this.mmhp = i;
    }

    public int getMchp() {
        return this.mchp;
    }

    public void setMchp(int i) {
        this.mchp = i;
    }

    public long getPowerLost() {
        return this.powerLost;
    }

    public void setPowerLost(long j) {
        this.powerLost = j;
    }

    public int getDead() {
        return this.dead;
    }

    public void setDead(int i) {
        this.dead = i;
    }

    public int getmLevel() {
        return this.mLevel;
    }

    public void setmLevel(int i) {
        this.mLevel = i;
    }
}
