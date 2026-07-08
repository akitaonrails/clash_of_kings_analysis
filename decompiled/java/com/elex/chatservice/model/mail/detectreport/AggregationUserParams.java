package com.elex.chatservice.model.mail.detectreport;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AggregationUserParams {
    private String abbr;
    private List<ReinAboutDetailParams> armys;
    private int level;
    private String name;
    private String pic;
    private int picVer;
    private int total;

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public String getAbbr() {
        return this.abbr;
    }

    public void setAbbr(String str) {
        this.abbr = str;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public int getTotal() {
        return this.total;
    }

    public void setTotal(int i) {
        this.total = i;
    }

    public List<ReinAboutDetailParams> getArmys() {
        return this.armys;
    }

    public void setArmys(List<ReinAboutDetailParams> list) {
        this.armys = list;
    }

    public String getPic() {
        return this.pic;
    }

    public void setPic(String str) {
        this.pic = str;
    }

    public int getPicVer() {
        return this.picVer;
    }

    public void setPicVer(int i) {
        this.picVer = i;
    }
}
