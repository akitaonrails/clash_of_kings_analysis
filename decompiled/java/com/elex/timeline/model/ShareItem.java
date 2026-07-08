package com.elex.timeline.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class ShareItem implements Serializable {
    private String createTime;
    private String createUid;
    private String shareToPlatform;
    private String shareUrl;
    private String topicId;

    public ShareItem() {
    }

    public ShareItem(String str, String str2, String str3, String str4, String str5) {
        this.createUid = str;
        this.createTime = str2;
        this.topicId = str3;
        this.shareToPlatform = str4;
        this.shareUrl = str5;
    }

    public String getCreateUid() {
        return this.createUid;
    }

    public void setCreateUid(String str) {
        this.createUid = str;
    }

    public String getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(String str) {
        this.createTime = str;
    }

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }

    public String getShareToPlatform() {
        return this.shareToPlatform;
    }

    public void setShareToPlatform(String str) {
        this.shareToPlatform = str;
    }

    public String getShareUrl() {
        return this.shareUrl;
    }

    public void setShareUrl(String str) {
        this.shareUrl = str;
    }
}
