package com.elex.chatservice.model.mail.detectreport;

import com.elex.chatservice.model.mail.battle.DragonFightParams;
import com.elex.chatservice.model.mail.battle.NewGeneralInfo;
import com.elex.chatservice.model.mail.battle.RewardParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class DetectReportMailContents {
    private List<String> ability;
    private AggregationParams aggregation;
    private String barbarionConfigId;
    private int barbarionCurrentArmyCount;
    private int barbarionCurrentDef;
    private List<RewardParams> barbarionReward;
    private int barbarionTotalArmyCount;
    private int barbarionTotalDef;
    private int ckf;
    private String contents;
    private DefenceParams defence;
    private FortParams fort;
    private List<NewGeneralInfo> generalList;
    private String generalSkill;
    private String name;
    private long pointId;
    private int pointType;
    private int protectCD;
    private ReinAboutParams rein_about;
    private List<List<ReinAboutDetailParams>> rein_about_detail;
    private List<List<DragonFightParams>> rein_about_detail_pet_dragon;
    private List<ReinDetailParams> rein_detail;
    private ResourceParams resource;
    private List<ScienceParams> science;
    private List<TowerParams> tower;
    private UserInfoParams user;

    public List<NewGeneralInfo> getGeneralList() {
        return this.generalList;
    }

    public void setGeneralList(List<NewGeneralInfo> list) {
        this.generalList = list;
    }

    public List<List<DragonFightParams>> getRein_about_detail_pet_dragon() {
        return this.rein_about_detail_pet_dragon;
    }

    public void setRein_about_detail_pet_dragon(List<List<DragonFightParams>> list) {
        this.rein_about_detail_pet_dragon = list;
    }

    public ReinAboutParams getRein_about() {
        return this.rein_about;
    }

    public void setRein_about(ReinAboutParams reinAboutParams) {
        this.rein_about = reinAboutParams;
    }

    public List<ReinDetailParams> getRein_detail() {
        return this.rein_detail;
    }

    public void setRein_detail(List<ReinDetailParams> list) {
        this.rein_detail = list;
    }

    public List<TowerParams> getTower() {
        return this.tower;
    }

    public void setTower(List<TowerParams> list) {
        this.tower = list;
    }

    public DefenceParams getDefence() {
        return this.defence;
    }

    public void setDefence(DefenceParams defenceParams) {
        this.defence = defenceParams;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public ResourceParams getResource() {
        return this.resource;
    }

    public void setResource(ResourceParams resourceParams) {
        this.resource = resourceParams;
    }

    public long getPointId() {
        return this.pointId;
    }

    public void setPointId(long j) {
        this.pointId = j;
    }

    public List<List<ReinAboutDetailParams>> getRein_about_detail() {
        return this.rein_about_detail;
    }

    public void setRein_about_detail(List<List<ReinAboutDetailParams>> list) {
        this.rein_about_detail = list;
    }

    public FortParams getFort() {
        return this.fort;
    }

    public void setFort(FortParams fortParams) {
        this.fort = fortParams;
    }

    public UserInfoParams getUser() {
        return this.user;
    }

    public void setUser(UserInfoParams userInfoParams) {
        this.user = userInfoParams;
    }

    public List<ScienceParams> getScience() {
        return this.science;
    }

    public void setScience(List<ScienceParams> list) {
        this.science = list;
    }

    public int getPointType() {
        return this.pointType;
    }

    public void setPointType(int i) {
        this.pointType = i;
    }

    public String getContents() {
        return this.contents;
    }

    public void setContents(String str) {
        this.contents = str;
    }

    public List<String> getAbility() {
        return this.ability;
    }

    public void setAbility(List<String> list) {
        this.ability = list;
    }

    public int getCkf() {
        return this.ckf;
    }

    public void setCkf(int i) {
        this.ckf = i;
    }

    public AggregationParams getAggregation() {
        return this.aggregation;
    }

    public void setAggregation(AggregationParams aggregationParams) {
        this.aggregation = aggregationParams;
    }

    public String getGeneralSkill() {
        return this.generalSkill;
    }

    public void setGeneralSkill(String str) {
        this.generalSkill = str;
    }

    public String getBarbarionConfigId() {
        return this.barbarionConfigId;
    }

    public void setBarbarionConfigId(String str) {
        this.barbarionConfigId = str;
    }

    public List<RewardParams> getBarbarionReward() {
        return this.barbarionReward;
    }

    public void setBarbarionReward(List<RewardParams> list) {
        this.barbarionReward = list;
    }

    public int getBarbarionCurrentDef() {
        return this.barbarionCurrentDef;
    }

    public void setBarbarionCurrentDef(int i) {
        this.barbarionCurrentDef = i;
    }

    public int getBarbarionCurrentArmyCount() {
        return this.barbarionCurrentArmyCount;
    }

    public void setBarbarionCurrentArmyCount(int i) {
        this.barbarionCurrentArmyCount = i;
    }

    public int getBarbarionTotalArmyCount() {
        return this.barbarionTotalArmyCount;
    }

    public void setBarbarionTotalArmyCount(int i) {
        this.barbarionTotalArmyCount = i;
    }

    public int getBarbarionTotalDef() {
        return this.barbarionTotalDef;
    }

    public void setBarbarionTotalDef(int i) {
        this.barbarionTotalDef = i;
    }

    public int getProtectCD() {
        return this.protectCD;
    }

    public void setProtectCD(int i) {
        this.protectCD = i;
    }
}
