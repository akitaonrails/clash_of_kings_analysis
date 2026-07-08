package com.elex.chatservice.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FlyMutiRewardInfo {
    private List<FlyRewardInfo> flyReward;
    private List<FlyRewardInfo> flyToolReward;

    public List<FlyRewardInfo> getFlyToolReward() {
        return this.flyToolReward;
    }

    public void setFlyToolReward(List<FlyRewardInfo> list) {
        this.flyToolReward = list;
    }

    public List<FlyRewardInfo> getFlyReward() {
        return this.flyReward;
    }

    public void setFlyReward(List<FlyRewardInfo> list) {
        this.flyReward = list;
    }
}
