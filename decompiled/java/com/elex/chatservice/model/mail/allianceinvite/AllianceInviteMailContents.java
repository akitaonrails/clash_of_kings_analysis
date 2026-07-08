package com.elex.chatservice.model.mail.allianceinvite;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceInviteMailContents {
    private String allianceId;
    private String allianceLang;
    private String alliancename;
    private String contents;
    private int curMember;
    private int deal;
    private long fightpower;
    private String iconAlliance;
    private String learderName;
    private int maxMember;

    public String getIconAlliance() {
        return this.iconAlliance;
    }

    public void setIconAlliance(String str) {
        this.iconAlliance = str;
    }

    public String getAllianceLang() {
        return this.allianceLang;
    }

    public void setAllianceLang(String str) {
        this.allianceLang = str;
    }

    public int getDeal() {
        return this.deal;
    }

    public void setDeal(int i) {
        this.deal = i;
    }

    public String getContents() {
        return this.contents;
    }

    public void setContents(String str) {
        this.contents = str;
    }

    public long getFightpower() {
        return this.fightpower;
    }

    public void setFightpower(long j) {
        this.fightpower = j;
    }

    public String getLearderName() {
        return this.learderName;
    }

    public void setLearderName(String str) {
        this.learderName = str;
    }

    public String getAlliancename() {
        return this.alliancename;
    }

    public void setAlliancename(String str) {
        this.alliancename = str;
    }

    public int getCurMember() {
        return this.curMember;
    }

    public void setCurMember(int i) {
        this.curMember = i;
    }

    public String getAllianceId() {
        return this.allianceId;
    }

    public void setAllianceId(String str) {
        this.allianceId = str;
    }

    public int getMaxMember() {
        return this.maxMember;
    }

    public void setMaxMember(int i) {
        this.maxMember = i;
    }
}
