package com.elex.chatservice.model.mail.battle;

/* JADX INFO: loaded from: classes3.dex */
public class Content {
    private String atkName;
    private String defName;
    private String npcId;
    private String warPoint;
    private int win;

    public String getWarPoint() {
        return this.warPoint;
    }

    public void setWarPoint(String str) {
        this.warPoint = str;
    }

    public String getNpcId() {
        return this.npcId;
    }

    public void setNpcId(String str) {
        this.npcId = str;
    }

    public String getDefName() {
        return this.defName;
    }

    public void setDefName(String str) {
        this.defName = str;
    }

    public String getAtkName() {
        return this.atkName;
    }

    public void setAtkName(String str) {
        this.atkName = str;
    }

    public int getWin() {
        return this.win;
    }

    public void setWin(int i) {
        this.win = i;
    }
}
