package com.elex.chatservice.model;

import com.elex.chatservice.chat.knight.model.MemberInfo;
import com.google.gson.annotations.SerializedName;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public class RoomInfoPush extends RoomInfo implements Serializable {
    private String channelId;
    private int channelType;
    private String creatorUserId;

    @SerializedName("members")
    public ArrayList<String> members;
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
