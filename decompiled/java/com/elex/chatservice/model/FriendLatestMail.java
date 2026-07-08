package com.elex.chatservice.model;

/* JADX INFO: loaded from: classes3.dex */
public class FriendLatestMail {
    private String latestMail;
    private String uid;

    public FriendLatestMail(String str, String str2) {
        this.uid = str;
        this.latestMail = str2;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getLatestMail() {
        return this.latestMail;
    }

    public void setLatestMail(String str) {
        this.latestMail = str;
    }
}
