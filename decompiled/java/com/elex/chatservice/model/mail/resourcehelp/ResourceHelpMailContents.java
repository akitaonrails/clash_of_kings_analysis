package com.elex.chatservice.model.mail.resourcehelp;

import com.elex.chatservice.model.mail.battle.RewardParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ResourceHelpMailContents {
    private String alliance;
    private String createTime;
    private String fromName;
    private int level;
    private String pic;
    private int pointId;
    private List<RewardParams> reward;
    private String traderAlliance;
    private String uid;

    public List<RewardParams> getReward() {
        return this.reward;
    }

    public void setReward(List<RewardParams> list) {
        this.reward = list;
    }

    public String getTraderAlliance() {
        return this.traderAlliance;
    }

    public void setTraderAlliance(String str) {
        this.traderAlliance = str;
    }

    public int getPointId() {
        return this.pointId;
    }

    public void setPointId(int i) {
        this.pointId = i;
    }

    public String getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(String str) {
        this.createTime = str;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getFromName() {
        return this.fromName;
    }

    public void setFromName(String str) {
        this.fromName = str;
    }

    public String getPic() {
        return this.pic;
    }

    public void setPic(String str) {
        this.pic = str;
    }

    public String getAlliance() {
        return this.alliance;
    }

    public void setAlliance(String str) {
        this.alliance = str;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }
}
