package com.elex.chatservice.chatui.mamager.model;

import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;

/* JADX INFO: loaded from: classes.dex */
public class AllianceInfo {
    private String allianceId;
    private long createTime;
    private long joinTime;

    @SerializedName("currentNum")
    private int memberCount;
    private int rank;

    public String getAllianceId() {
        return this.allianceId;
    }

    public void setAllianceId(String str) {
        this.allianceId = str;
    }

    public int getMemberCount() {
        return this.memberCount;
    }

    public void setMemberCount(int i) {
        this.memberCount = i;
    }

    public int getRank() {
        return this.rank;
    }

    public void setRank(int i) {
        this.rank = i;
    }

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public long getJoinTime() {
        return this.joinTime;
    }

    public void setJoinTime(long j) {
        this.joinTime = j;
    }

    public static AllianceInfo parse(String str) {
        try {
            return (AllianceInfo) JsonUtils.fromJson(str, AllianceInfo.class);
        } catch (Exception unused) {
            return new AllianceInfo();
        }
    }
}
