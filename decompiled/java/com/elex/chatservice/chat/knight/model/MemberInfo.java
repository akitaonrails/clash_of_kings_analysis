package com.elex.chatservice.chat.knight.model;

/* JADX INFO: loaded from: classes.dex */
public class MemberInfo {
    String allianceId;
    String headPicUrl;
    int serverId;
    String userName;

    public MemberInfo(int i, String str, String str2) {
        this.serverId = i;
        this.allianceId = str;
        this.userName = str2;
    }

    public int getServerId() {
        return this.serverId;
    }

    public void setServerId(int i) {
        this.serverId = i;
    }

    public String getAllianceId() {
        return this.allianceId;
    }

    public void setAllianceId(String str) {
        this.allianceId = str;
    }

    public String getUserName() {
        return this.userName;
    }

    public void setUserName(String str) {
        this.userName = str;
    }

    public String getHeadPicUrl() {
        return this.headPicUrl;
    }

    public void setHeadPicUrl(String str) {
        this.headPicUrl = str;
    }
}
