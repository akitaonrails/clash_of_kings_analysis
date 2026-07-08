package com.elex.chatservice.model.mail.newworldboss;

import com.elex.chatservice.model.mail.monster.AttParams;
import com.elex.chatservice.model.mail.monster.DefParams;
import com.elex.chatservice.model.mail.monster.RateRewardParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class NewWorldBossMailContents {
    private AttParams att;
    private BossParams boss;
    private String createTime;
    private DefParams def;
    private int firstKill;
    private List<RateRewardParams> rateReward;
    private String reportUid;
    private String stat;
    private int type;
    private String uid;
    private int xy;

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

    public DefParams getDef() {
        return this.def;
    }

    public void setDef(DefParams defParams) {
        this.def = defParams;
    }

    public AttParams getAtt() {
        return this.att;
    }

    public void setAtt(AttParams attParams) {
        this.att = attParams;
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

    public int getXy() {
        return this.xy;
    }

    public void setXy(int i) {
        this.xy = i;
    }

    public int getFirstKill() {
        return this.firstKill;
    }

    public void setFirstKill(int i) {
        this.firstKill = i;
    }

    public String getStat() {
        return this.stat;
    }

    public void setStat(String str) {
        this.stat = str;
    }

    public BossParams getBoss() {
        return this.boss;
    }

    public void setBoss(BossParams bossParams) {
        this.boss = bossParams;
    }
}
