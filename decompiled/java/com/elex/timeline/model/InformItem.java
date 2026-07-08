package com.elex.timeline.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class InformItem extends BaseModel implements Serializable {
    private String fromUid;
    private String topicId;

    public String getFromUid() {
        return this.fromUid;
    }

    public void setFromUid(String str) {
        this.fromUid = str;
    }

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }
}
