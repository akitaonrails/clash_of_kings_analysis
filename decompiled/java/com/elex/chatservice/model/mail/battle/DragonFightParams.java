package com.elex.chatservice.model.mail.battle;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class DragonFightParams {
    private int decFriendly;
    private int dragonId;
    private List<DragonReportParams> dragonReport;
    private int friendly;
    private int kill;
    private int level;
    private List<DragonTalentSkill> talentSkillArray;

    public List<DragonTalentSkill> getTalentSkillArray() {
        return this.talentSkillArray;
    }

    public void setTalentSkillArray(List<DragonTalentSkill> list) {
        this.talentSkillArray = list;
    }

    public List<DragonReportParams> getDragonReport() {
        return this.dragonReport;
    }

    public void setDragonReport(List<DragonReportParams> list) {
        this.dragonReport = list;
    }

    public int getDragonId() {
        return this.dragonId;
    }

    public void setDragonId(int i) {
        this.dragonId = i;
    }

    public int getKill() {
        return this.kill;
    }

    public void setKill(int i) {
        this.kill = i;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public int getFriendly() {
        return this.friendly;
    }

    public void setFriendly(int i) {
        this.friendly = i;
    }

    public int getDecFriendly() {
        return this.decFriendly;
    }

    public void setDecFriendly(int i) {
        this.decFriendly = i;
    }
}
