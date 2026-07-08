package com.elex.chatservice.model.mail.battle;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class NewGeneralInfo {
    private String generalId;
    private int level;
    private List<String> skillList;
    private String userId;

    public String getUserId() {
        return this.userId;
    }

    public void setUserId(String str) {
        this.userId = str;
    }

    public String getGeneralId() {
        return this.generalId;
    }

    public void setGeneralId(String str) {
        this.generalId = str;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public void setSkillList(List<String> list) {
        this.skillList = list;
    }

    public List<String> getSkillList() {
        return this.skillList;
    }
}
