package com.elex.timeline.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class TopiclikeItem extends BaseModel implements Serializable {
    private long createTime;
    private String createUid;
    private String likeId;
    private String topicId;

    public TopiclikeItem() {
    }

    public TopiclikeItem(String str, long j) {
        this.likeId = str;
        this.createTime = j;
    }

    public String getTopicid() {
        return this.topicId;
    }

    public void setTopicid(String str) {
        this.topicId = str;
    }

    public String getLikeId() {
        return this.likeId;
    }

    public void setLikeId(String str) {
        this.likeId = str;
    }

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public String getCreateUid() {
        return this.createUid;
    }

    public void setCreateUid(String str) {
        this.createUid = str;
    }
}
