package com.elex.chatservice.model.mail.battle;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class BattleMailContents {
    private int allKill;
    private AllianceParams atkAlliance;
    private ArmyTotalParams atkArmyTotal;
    private List<NewGeneralInfo> atkBattleGenerals;
    private List<DragonFightParams> atkDrag;
    private List<GenParams> atkGen;
    private List<Integer> atkGenKill;
    private List<HelpReportParams> atkHelpReport;
    private List<String> atkHelper;
    private long atkPowerLost;
    private List<ArmyParams> atkReport;
    private UserParams atkUser;
    private List<String> atkWarEffect;
    private String barbarionConfigId;
    private int battleType;
    private int ckf;
    private CkfWarInfoParams ckfWarInfo;
    private String createTime;
    private AllianceParams defAlliance;
    private ArmyTotalParams defArmyTotal;
    private List<NewGeneralInfo> defBattleGenerals;
    private int defBeKilledCount;
    private List<DragonFightParams> defDrag;
    private List<ArmyParams> defFortLost;
    private List<GenParams> defGen;
    private List<Integer> defGenKill;
    private List<HelpReportParams> defHelpReport;
    private List<String> defHelper;
    private long defPowerLost;
    private boolean defProtectActivate;
    private List<ArmyParams> defReport;
    private List<TowerKillParams> defTowerKill;
    private UserParams defUser;
    private List<String> dfWarEffect;
    private int failTimes;
    private long grantTitileTime;
    private boolean honorExceedMax;
    private boolean isResourceShieldState;
    private int isSuperAggregation;
    private int killRound;
    private int level;
    private int monsterLevel;
    private int msReport;
    private int pointType;
    private RemainResourceParams remainResource;
    private String reportUid;
    private List<RewardParams> reward;
    private List<RewardParams> rewardArmy;
    private int serverType;
    private int type;
    private String uid;
    private int userKill;
    private int userScore;
    private String warPoint;
    private int warServerId;
    private int winPercent;
    private String winner;

    public List<NewGeneralInfo> getAtkBattleGenerals() {
        return this.atkBattleGenerals;
    }

    public void setAtkBattleGenerals(List<NewGeneralInfo> list) {
        this.atkBattleGenerals = list;
    }

    public List<NewGeneralInfo> getDefBattleGenerals() {
        return this.defBattleGenerals;
    }

    public void setDefBattleGenerals(List<NewGeneralInfo> list) {
        this.defBattleGenerals = list;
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

    public boolean isResourceShieldState() {
        return this.isResourceShieldState;
    }

    public void setResourceShieldState(boolean z) {
        this.isResourceShieldState = z;
    }

    public long getAtkPowerLost() {
        return this.atkPowerLost;
    }

    public void setAtkPowerLost(long j) {
        this.atkPowerLost = j;
    }

    public long getDefPowerLost() {
        return this.defPowerLost;
    }

    public void setDefPowerLost(long j) {
        this.defPowerLost = j;
    }

    public String getWinner() {
        return this.winner;
    }

    public void setWinner(String str) {
        this.winner = str;
    }

    public int getBattleType() {
        return this.battleType;
    }

    public void setBattleType(int i) {
        this.battleType = i;
    }

    public String getReportUid() {
        return this.reportUid;
    }

    public void setReportUid(String str) {
        this.reportUid = str;
    }

    public int getPointType() {
        return this.pointType;
    }

    public void setPointType(int i) {
        this.pointType = i;
    }

    public String getWarPoint() {
        return this.warPoint;
    }

    public void setWarPoint(String str) {
        this.warPoint = str;
    }

    public ArmyTotalParams getAtkArmyTotal() {
        return this.atkArmyTotal;
    }

    public void setAtkArmyTotal(ArmyTotalParams armyTotalParams) {
        this.atkArmyTotal = armyTotalParams;
    }

    public ArmyTotalParams getDefArmyTotal() {
        return this.defArmyTotal;
    }

    public void setDefArmyTotal(ArmyTotalParams armyTotalParams) {
        this.defArmyTotal = armyTotalParams;
    }

    public UserParams getDefUser() {
        return this.defUser;
    }

    public void setDefUser(UserParams userParams) {
        this.defUser = userParams;
    }

    public UserParams getAtkUser() {
        return this.atkUser;
    }

    public void setAtkUser(UserParams userParams) {
        this.atkUser = userParams;
    }

    public AllianceParams getAtkAlliance() {
        return this.atkAlliance;
    }

    public void setAtkAlliance(AllianceParams allianceParams) {
        this.atkAlliance = allianceParams;
    }

    public AllianceParams getDefAlliance() {
        return this.defAlliance;
    }

    public void setDefAlliance(AllianceParams allianceParams) {
        this.defAlliance = allianceParams;
    }

    public List<HelpReportParams> getAtkHelpReport() {
        return this.atkHelpReport;
    }

    public void setAtkHelpReport(List<HelpReportParams> list) {
        this.atkHelpReport = list;
    }

    public List<HelpReportParams> getDefHelpReport() {
        return this.defHelpReport;
    }

    public void setDefHelpReport(List<HelpReportParams> list) {
        this.defHelpReport = list;
    }

    public List<String> getAtkHelper() {
        return this.atkHelper;
    }

    public void setAtkHelper(List<String> list) {
        this.atkHelper = list;
    }

    public List<String> getDefHelper() {
        return this.defHelper;
    }

    public void setDefHelper(List<String> list) {
        this.defHelper = list;
    }

    public List<GenParams> getDefGen() {
        return this.defGen;
    }

    public void setDefGen(List<GenParams> list) {
        this.defGen = list;
    }

    public List<GenParams> getAtkGen() {
        return this.atkGen;
    }

    public void setAtkGen(List<GenParams> list) {
        this.atkGen = list;
    }

    public List<ArmyParams> getAtkReport() {
        return this.atkReport;
    }

    public void setAtkReport(List<ArmyParams> list) {
        this.atkReport = list;
    }

    public List<ArmyParams> getDefReport() {
        return this.defReport;
    }

    public void setDefReport(List<ArmyParams> list) {
        this.defReport = list;
    }

    public List<String> getAtkWarEffect() {
        return this.atkWarEffect;
    }

    public void setAtkWarEffect(List<String> list) {
        this.atkWarEffect = list;
    }

    public List<String> getDfWarEffect() {
        return this.dfWarEffect;
    }

    public void setDfWarEffect(List<String> list) {
        this.dfWarEffect = list;
    }

    public List<ArmyParams> getDefFortLost() {
        return this.defFortLost;
    }

    public void setDefFortLost(List<ArmyParams> list) {
        this.defFortLost = list;
    }

    public List<RewardParams> getReward() {
        return this.reward;
    }

    public void setReward(List<RewardParams> list) {
        this.reward = list;
    }

    public List<TowerKillParams> getDefTowerKill() {
        return this.defTowerKill;
    }

    public void setDefTowerKill(List<TowerKillParams> list) {
        this.defTowerKill = list;
    }

    public List<Integer> getAtkGenKill() {
        return this.atkGenKill;
    }

    public void setAtkGenKill(List<Integer> list) {
        this.atkGenKill = list;
    }

    public List<Integer> getDefGenKill() {
        return this.defGenKill;
    }

    public void setDefGenKill(List<Integer> list) {
        this.defGenKill = list;
    }

    public boolean isDefProtectActivate() {
        return this.defProtectActivate;
    }

    public void setDefProtectActivate(boolean z) {
        this.defProtectActivate = z;
    }

    public long getGrantTitileTime() {
        return this.grantTitileTime;
    }

    public void setGrantTitileTime(long j) {
        this.grantTitileTime = j;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int i) {
        this.level = i;
    }

    public int getUserKill() {
        return this.userKill;
    }

    public void setUserKill(int i) {
        this.userKill = i;
    }

    public int getFailTimes() {
        return this.failTimes;
    }

    public void setFailTimes(int i) {
        this.failTimes = i;
    }

    public int getWinPercent() {
        return this.winPercent;
    }

    public void setWinPercent(int i) {
        this.winPercent = i;
    }

    public int getMonsterLevel() {
        return this.monsterLevel;
    }

    public void setMonsterLevel(int i) {
        this.monsterLevel = i;
    }

    public int getUserScore() {
        return this.userScore;
    }

    public void setUserScore(int i) {
        this.userScore = i;
    }

    public int getAllKill() {
        return this.allKill;
    }

    public void setAllKill(int i) {
        this.allKill = i;
    }

    public int getMsReport() {
        return this.msReport;
    }

    public void setMsReport(int i) {
        this.msReport = i;
    }

    public int getKillRound() {
        return this.killRound;
    }

    public void setKillRound(int i) {
        this.killRound = i;
    }

    public int getDefBeKilledCount() {
        return this.defBeKilledCount;
    }

    public void setDefBeKilledCount(int i) {
        this.defBeKilledCount = i;
    }

    public int getCkf() {
        return this.ckf;
    }

    public void setCkf(int i) {
        this.ckf = i;
    }

    public CkfWarInfoParams getCkfWarInfo() {
        return this.ckfWarInfo;
    }

    public void setCkfWarInfo(CkfWarInfoParams ckfWarInfoParams) {
        this.ckfWarInfo = ckfWarInfoParams;
    }

    public RemainResourceParams getRemainResource() {
        return this.remainResource;
    }

    public void setRemainResource(RemainResourceParams remainResourceParams) {
        this.remainResource = remainResourceParams;
    }

    public int getServerType() {
        return this.serverType;
    }

    public void setServerType(int i) {
        this.serverType = i;
    }

    public int getIsSuperAggregation() {
        return this.isSuperAggregation;
    }

    public void setIsSuperAggregation(int i) {
        this.isSuperAggregation = i;
    }

    public int getWarServerId() {
        return this.warServerId;
    }

    public void setWarServerId(int i) {
        this.warServerId = i;
    }

    public List<RewardParams> getRewardArmy() {
        return this.rewardArmy;
    }

    public List<DragonFightParams> getAtkDrag() {
        return this.atkDrag;
    }

    public void setAtkDrag(List<DragonFightParams> list) {
        this.atkDrag = list;
    }

    public List<DragonFightParams> getDefDrag() {
        return this.defDrag;
    }

    public void setDefDrag(List<DragonFightParams> list) {
        this.defDrag = list;
    }

    public void setRewardArmy(List<RewardParams> list) {
        this.rewardArmy = list;
    }

    public String getBarbarionConfigId() {
        return this.barbarionConfigId;
    }

    public void setBarbarionConfigId(String str) {
        this.barbarionConfigId = str;
    }

    public boolean isHonorExceedMax() {
        return this.honorExceedMax;
    }

    public void setHonorExceedMax(boolean z) {
        this.honorExceedMax = z;
    }
}
