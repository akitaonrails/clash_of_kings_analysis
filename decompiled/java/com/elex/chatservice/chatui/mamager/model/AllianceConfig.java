package com.elex.chatservice.chatui.mamager.model;

import com.elex.chatservice.model.TimeManager;
import java.util.HashSet;
import java.util.Set;

/* JADX INFO: loaded from: classes.dex */
public class AllianceConfig {
    private static final long DEFAULT_CREATE_TIME = 259200000;
    private static final long DEFAULT_JOIN_TIME = 518400000;
    private static final long HOUR = 3600000;
    final double mCreateTime;
    final Set<String> mIdSet;
    final double mJoinTime;
    final int mMemberCount;
    final int mRank;

    public AllianceConfig() {
        this.mIdSet = new HashSet();
        this.mMemberCount = -1;
        this.mRank = -1;
        this.mCreateTime = -1.0d;
        this.mJoinTime = -1.0d;
    }

    public AllianceConfig(Set<String> set, int i, int i2, double d, double d2) {
        HashSet hashSet = new HashSet();
        this.mIdSet = hashSet;
        hashSet.addAll(set);
        this.mMemberCount = i;
        this.mRank = i2;
        this.mCreateTime = d * 3600000.0d;
        this.mJoinTime = d2 * 3600000.0d;
    }

    public boolean isEnable(AllianceInfo allianceInfo) {
        if (allianceInfo == null) {
            return false;
        }
        long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
        double d = this.mCreateTime;
        if (d < 0.0d) {
            d = 2.592E8d;
        }
        if (currentTimeMS - allianceInfo.getCreateTime() < d) {
            return false;
        }
        double d2 = this.mJoinTime;
        if (d2 < 0.0d) {
            d2 = 5.184E8d;
        }
        if (currentTimeMS - allianceInfo.getJoinTime() < d2) {
            return false;
        }
        Set<String> set = this.mIdSet;
        if (set != null && !set.isEmpty() && !this.mIdSet.contains(allianceInfo.getAllianceId())) {
            return false;
        }
        if (this.mMemberCount < 0 || allianceInfo.getMemberCount() >= this.mMemberCount) {
            return this.mRank < 0 || allianceInfo.getRank() >= this.mRank;
        }
        return false;
    }
}
