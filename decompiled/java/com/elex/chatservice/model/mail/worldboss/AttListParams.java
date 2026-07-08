package com.elex.chatservice.model.mail.worldboss;

import com.elex.chatservice.model.mail.monster.AttParams;

/* JADX INFO: loaded from: classes3.dex */
public class AttListParams {
    private AttParams att;
    private int leader;
    private String name;
    private String pic;
    private int picVer;
    private String uid;

    public int getPicVer() {
        return this.picVer;
    }

    public void setPicVer(int i) {
        this.picVer = i;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public int getLeader() {
        return this.leader;
    }

    public void setLeader(int i) {
        this.leader = i;
    }

    public AttParams getAtt() {
        return this.att;
    }

    public void setAtt(AttParams attParams) {
        this.att = attParams;
    }

    public String getPic() {
        return this.pic;
    }

    public void setPic(String str) {
        this.pic = str;
    }
}
