package com.elex.chatservice.chat.knight.model;

import java.io.Serializable;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public class KnightRooms implements Serializable {
    private String channelId;
    private int channelType;
    private String creatorUserId;
    private HashMap<String, MemberInfo> team1Members;
    private HashMap<String, MemberInfo> team2Members;

    public String getChannelId() {
        return this.channelId;
    }

    public void setChannelId(String str) {
        this.channelId = str;
    }

    public int getChannelType() {
        return this.channelType;
    }

    public void setChannelType(int i) {
        this.channelType = i;
    }

    public String getCreatorUserId() {
        return this.creatorUserId;
    }

    public void setCreatorUserId(String str) {
        this.creatorUserId = str;
    }

    public HashMap<String, MemberInfo> getTeam1Members() {
        return this.team1Members;
    }

    public void setTeam1Members(HashMap<String, MemberInfo> map) {
        this.team1Members = map;
    }

    public HashMap<String, MemberInfo> getTeam2Members() {
        return this.team2Members;
    }

    public void setTeam2Members(HashMap<String, MemberInfo> map) {
        this.team2Members = map;
    }
}
