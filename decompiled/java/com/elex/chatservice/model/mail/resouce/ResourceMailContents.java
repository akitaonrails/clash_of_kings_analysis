package com.elex.chatservice.model.mail.resouce;

import com.elex.chatservice.model.mail.battle.RewardParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ResourceMailContents {
    private String createTime;
    private List<DropParams> drop;
    private int level;
    private int pointId;
    private List<RewardParams> reward;
    private String uid;

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public List<RewardParams> getReward() {
        return this.reward;
    }

    public void setReward(List<RewardParams> list) {
        this.reward = list;
    }

    public List<DropParams> getDrop() {
        return this.drop;
    }

    public void setDrop(List<DropParams> list) {
        this.drop = list;
    }

    public int getPointId() {
        return this.pointId;
    }

    public void setPointId(int i) {
        this.pointId = i;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(String str) {
        this.createTime = str;
    }
}
