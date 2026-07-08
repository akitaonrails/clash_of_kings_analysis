package com.elex.timeline.model;

import com.elex.timeline.manager.UserManager;

/* JADX INFO: loaded from: classes3.dex */
public class MsgInfo extends BaseModel {
    public static final int CHANNEL_TYPE_TXT = 1;
    private String media;
    private String receiverUid;
    private long sendLocalTime;
    private String senderUid;
    private String text;
    private int type;
    private int version;

    public int getVersion() {
        return this.version;
    }

    public void setVersion(int i) {
        this.version = i;
    }

    public String getSenderUid() {
        return this.senderUid;
    }

    public void setSenderUid(String str) {
        this.senderUid = str;
    }

    public String getReceiverUid() {
        return this.receiverUid;
    }

    public void setReceiverUid(String str) {
        this.receiverUid = str;
    }

    public int getType() {
        return this.type;
    }

    public void setType(int i) {
        this.type = i;
    }

    public String getText() {
        return this.text;
    }

    public void setText(String str) {
        this.text = str;
    }

    public String getMedia() {
        return this.media;
    }

    public void setMedia(String str) {
        this.media = str;
    }

    public long getSendLocalTime() {
        return this.sendLocalTime;
    }

    public void setSendLocalTime(long j) {
        this.sendLocalTime = j;
    }

    public boolean isSend() {
        return UserManager.getInstance().user.getUid().equalsIgnoreCase(this.senderUid);
    }
}
