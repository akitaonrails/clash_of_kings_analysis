package com.elex.chatservice.model.mail.inviteteleport;

/* JADX INFO: loaded from: classes3.dex */
public class InviteTeleportMailContents {
    private int deal;
    private String inviteeName;
    private String inviteeUid;
    private String inviterName;
    private String inviterUid;
    private String message;
    private String pic;
    private int picVer;
    private String targetPoint;

    public String getMessage() {
        return this.message;
    }

    public void setMessage(String str) {
        this.message = str;
    }

    public String getInviterName() {
        return this.inviterName;
    }

    public void setInviterName(String str) {
        this.inviterName = str;
    }

    public int getDeal() {
        return this.deal;
    }

    public void setDeal(int i) {
        this.deal = i;
    }

    public String getInviteeUid() {
        return this.inviteeUid;
    }

    public void setInviteeUid(String str) {
        this.inviteeUid = str;
    }

    public String getTargetPoint() {
        return this.targetPoint;
    }

    public void setTargetPoint(String str) {
        this.targetPoint = str;
    }

    public String getInviteeName() {
        return this.inviteeName;
    }

    public void setInviteeName(String str) {
        this.inviteeName = str;
    }

    public String getInviterUid() {
        return this.inviterUid;
    }

    public void setInviterUid(String str) {
        this.inviterUid = str;
    }

    public String getPic() {
        return this.pic;
    }

    public void setPic(String str) {
        this.pic = str;
    }

    public int getPicVer() {
        return this.picVer;
    }

    public void setPicVer(int i) {
        this.picVer = i;
    }
}
