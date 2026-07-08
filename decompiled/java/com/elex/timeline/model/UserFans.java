package com.elex.timeline.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class UserFans extends BaseModel implements Serializable {
    private long time;
    private String uid;

    public UserFans(String str, long j) {
        this.uid = str;
        this.time = j;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public long getTime() {
        return this.time;
    }

    public void setTime(long j) {
        this.time = j;
    }

    public UserFans() {
    }
}
