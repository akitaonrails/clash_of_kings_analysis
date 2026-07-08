package com.elex.chatservice.model.mail.battle;

/* JADX INFO: loaded from: classes3.dex */
public class ArmyParams {
    private String armId;
    private int dead;
    private int exp;
    private int heal;
    private int hurt;
    private int kill;
    private int num;
    private String skills;
    private int star;

    public int getExp() {
        return this.exp;
    }

    public void setExp(int i) {
        this.exp = i;
    }

    public String getArmId() {
        return this.armId;
    }

    public void setArmId(String str) {
        this.armId = str;
    }

    public int getNum() {
        return this.num;
    }

    public void setNum(int i) {
        this.num = i;
    }

    public int getHurt() {
        return this.hurt;
    }

    public void setHurt(int i) {
        this.hurt = i;
    }

    public int getKill() {
        return this.kill;
    }

    public void setKill(int i) {
        this.kill = i;
    }

    public int getDead() {
        return this.dead;
    }

    public void setDead(int i) {
        this.dead = i;
    }

    public int getStar() {
        return this.star;
    }

    public void setStar(int i) {
        this.star = i;
    }

    public int getHeal() {
        return this.heal;
    }

    public void setHeal(int i) {
        this.heal = i;
    }

    public String getSkills() {
        return this.skills;
    }

    public void setSkills(String str) {
        this.skills = str;
    }
}
