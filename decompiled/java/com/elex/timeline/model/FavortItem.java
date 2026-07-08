package com.elex.timeline.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class FavortItem extends BaseModel implements Serializable {
    private String headUrl;
    private String id;
    private String uid;
    private String userName;

    public FavortItem() {
    }

    public FavortItem(String str, String str2, String str3, String str4) {
        this.id = str;
        this.uid = str2;
        this.userName = str3;
        this.headUrl = str4;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getUserName() {
        return this.userName;
    }

    public void setUserName(String str) {
        this.userName = str;
    }

    public String getHeadUrl() {
        return this.headUrl;
    }

    public void setHeadUrl(String str) {
        this.headUrl = str;
    }
}
