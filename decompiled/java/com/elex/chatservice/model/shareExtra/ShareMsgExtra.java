package com.elex.chatservice.model.shareExtra;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ShareMsgExtra {
    private List<String> actionArgs;
    private ShareContent description;
    private String icon;
    private MediaContent mediaContent;
    private ShareContent title;

    public String getIcon() {
        return this.icon;
    }

    public void setIcon(String str) {
        this.icon = str;
    }

    public ShareContent getTitle() {
        return this.title;
    }

    public void setTitle(ShareContent shareContent) {
        this.title = shareContent;
    }

    public ShareContent getDescription() {
        return this.description;
    }

    public void setDescription(ShareContent shareContent) {
        this.description = shareContent;
    }

    public MediaContent getMediaContent() {
        return this.mediaContent;
    }

    public void setMediaContent(MediaContent mediaContent) {
        this.mediaContent = mediaContent;
    }

    public List<String> getActionArgs() {
        return this.actionArgs;
    }

    public void setActionArgs(List<String> list) {
        this.actionArgs = list;
    }
}
