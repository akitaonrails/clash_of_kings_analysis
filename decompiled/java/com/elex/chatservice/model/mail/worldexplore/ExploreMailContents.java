package com.elex.chatservice.model.mail.worldexplore;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ExploreMailContents {
    private long exploredTime;
    private int point;
    private List<ExporeRewardParams> reward;
    private String trap;

    public int getPoint() {
        return this.point;
    }

    public void setPoint(int i) {
        this.point = i;
    }

    public long getExploredTime() {
        return this.exploredTime;
    }

    public void setExploredTime(long j) {
        this.exploredTime = j;
    }

    public List<ExporeRewardParams> getReward() {
        return this.reward;
    }

    public void setReward(List<ExporeRewardParams> list) {
        this.reward = list;
    }

    public String getTrap() {
        return this.trap;
    }

    public void setTrap(String str) {
        this.trap = str;
    }
}
