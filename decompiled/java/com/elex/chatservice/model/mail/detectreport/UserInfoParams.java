package com.elex.chatservice.model.mail.detectreport;

/* JADX INFO: loaded from: classes3.dex */
public class UserInfoParams {
    private String abbr;
    private String allianceName;
    private int count;
    private int level;
    private String name;
    private int noDef;
    private String pic;
    private int picVer;
    private long pointId;
    private int race;
    private int serverType;

    public int getNoDef() {
        return this.noDef;
    }

    public void setNoDef(int i) {
        this.noDef = i;
    }

    public int getCount() {
        return this.count;
    }

    public void setCount(int i) {
        this.count = i;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public long getPointId() {
        return this.pointId;
    }

    public void setPointId(long j) {
        this.pointId = j;
    }

    public String getAbbr() {
        return this.abbr;
    }

    public void setAbbr(String str) {
        this.abbr = str;
    }

    public String getPic() {
        return this.pic;
    }

    public void setPic(String str) {
        this.pic = str;
    }

    public String getAllianceName() {
        return this.allianceName;
    }

    public void setAllianceName(String str) {
        this.allianceName = str;
    }

    public int getPicVer() {
        return this.picVer;
    }

    public void setPicVer(int i) {
        this.picVer = i;
    }

    public int getServerType() {
        return this.serverType;
    }

    public void setServerType(int i) {
        this.serverType = i;
    }

    public int getRace() {
        return this.race;
    }

    public void setRace(int i) {
        this.race = i;
    }
}
