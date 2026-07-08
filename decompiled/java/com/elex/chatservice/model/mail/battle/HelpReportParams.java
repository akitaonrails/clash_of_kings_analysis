package com.elex.chatservice.model.mail.battle;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class HelpReportParams {
    private List<ArmyParams> armyInfo;
    private List<DragonFightParams> dragonInfo;
    private List<GenParams> genInfo;
    private List<Integer> genKill;
    private List<NewGeneralInfo> helperBattleGenerals;
    private String name;
    private int race;

    public List<NewGeneralInfo> getHelperBattleGenerals() {
        return this.helperBattleGenerals;
    }

    public void setHelperBattleGenerals(List<NewGeneralInfo> list) {
        this.helperBattleGenerals = list;
    }

    public List<Integer> getGenKill() {
        return this.genKill;
    }

    public void setGenKill(List<Integer> list) {
        this.genKill = list;
    }

    public List<GenParams> getGenInfo() {
        return this.genInfo;
    }

    public void setGenInfo(List<GenParams> list) {
        this.genInfo = list;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public List<ArmyParams> getArmyInfo() {
        return this.armyInfo;
    }

    public void setArmyInfo(List<ArmyParams> list) {
        this.armyInfo = list;
    }

    public List<DragonFightParams> getDragonInfo() {
        return this.dragonInfo;
    }

    public void setDragonInfo(List<DragonFightParams> list) {
        this.dragonInfo = list;
    }

    public void setRace(int i) {
        this.race = i;
    }

    public int getRace() {
        return this.race;
    }
}
