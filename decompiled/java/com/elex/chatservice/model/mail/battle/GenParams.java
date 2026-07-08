package com.elex.chatservice.model.mail.battle;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GenParams {
    private List<String> ability;
    private int att;
    private int defence;
    private String generalId;
    private int level;
    private List<SkillParams> skill;
    private int status;
    private String uuid;

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public int getDefence() {
        return this.defence;
    }

    public void setDefence(int i) {
        this.defence = i;
    }

    public List<SkillParams> getSkill() {
        return this.skill;
    }

    public void setSkill(List<SkillParams> list) {
        this.skill = list;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    public int getAtt() {
        return this.att;
    }

    public void setAtt(int i) {
        this.att = i;
    }

    public String getUuid() {
        return this.uuid;
    }

    public void setUuid(String str) {
        this.uuid = str;
    }

    public String getGeneralId() {
        return this.generalId;
    }

    public void setGeneralId(String str) {
        this.generalId = str;
    }

    public List<String> getAbility() {
        return this.ability;
    }

    public void setAbility(List<String> list) {
        this.ability = list;
    }
}
