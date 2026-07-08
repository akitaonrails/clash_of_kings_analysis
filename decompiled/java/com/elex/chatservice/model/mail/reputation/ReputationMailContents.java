package com.elex.chatservice.model.mail.reputation;

import com.elex.chatservice.model.mail.monster.RateRewardParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ReputationMailContents {
    private String channelid;
    private String contents;
    private String createTime;
    private String id;
    private String language;
    private List<RateRewardParams> rateReward;
    private String reportUid;
    private int rewardstatus;
    private int status;
    private String title;
    private int type;
    private String uid;

    public String getChannelid() {
        return this.channelid;
    }

    public void setChannelid(String str) {
        this.channelid = str;
    }

    public String getTitle() {
        return this.title;
    }

    public void setTitle(String str) {
        this.title = str;
    }

    public String getContents() {
        return this.contents;
    }

    public void setContents(String str) {
        this.contents = str;
    }

    public int getRewardstatus() {
        return this.rewardstatus;
    }

    public void setRewardstatus(int i) {
        this.rewardstatus = i;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    public String getLanguage() {
        return this.language;
    }

    public void setLanguage(String str) {
        this.language = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public int getType() {
        return this.type;
    }

    public void setType(int i) {
        this.type = i;
    }

    public String getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(String str) {
        this.createTime = str;
    }

    public List<RateRewardParams> getRateReward() {
        return this.rateReward;
    }

    public void setRateReward(List<RateRewardParams> list) {
        this.rateReward = list;
    }

    public String getReportUid() {
        return this.reportUid;
    }

    public void setReportUid(String str) {
        this.reportUid = str;
    }
}
