package com.elex.timeline.model;

import java.io.Serializable;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public class UpdatePersonInfo extends BaseModel implements Serializable {
    private String uid;
    private HashMap userInfoMap;

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public HashMap getUserInfoMap() {
        return this.userInfoMap;
    }

    public void setUserInfoMap(HashMap map) {
        this.userInfoMap = map;
    }
}
