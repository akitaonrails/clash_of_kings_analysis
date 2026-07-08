package com.elex.chatservice.model.mail.monster;

/* JADX INFO: loaded from: classes3.dex */
public class AttParams {
    private int dead;
    private int exp;
    private int generalExp;
    private int hurt;
    private int kill;
    private long powerLost;
    private String rwdPro;
    private int survived;
    private int total;

    public int getGeneralExp() {
        return this.generalExp;
    }

    public void setGeneralExp(int i) {
        this.generalExp = i;
    }

    public int getTotal() {
        return this.total;
    }

    public void setTotal(int i) {
        this.total = i;
    }

    public int getExp() {
        return this.exp;
    }

    public void setExp(int i) {
        this.exp = i;
    }

    public int getHurt() {
        return this.hurt;
    }

    public void setHurt(int i) {
        this.hurt = i;
    }

    public int getSurvived() {
        return this.survived;
    }

    public void setSurvived(int i) {
        this.survived = i;
    }

    public int getKill() {
        return this.kill;
    }

    public void setKill(int i) {
        this.kill = i;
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

    public String getRwdPro() {
        return this.rwdPro;
    }

    public void setRwdPro(String str) {
        this.rwdPro = str;
    }
}
