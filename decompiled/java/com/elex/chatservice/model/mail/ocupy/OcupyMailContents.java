package com.elex.chatservice.model.mail.ocupy;

import com.elex.chatservice.model.mail.battle.DragonFightParams;
import com.elex.chatservice.model.mail.battle.NewGeneralInfo;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class OcupyMailContents {
    private List<ArmysParams> arms;
    private List<NewGeneralInfo> battleGenerals;
    private int ckf;
    private List<DragonFightParams> defDrag;
    private boolean isTreasureMap;
    private int pointId;
    private int pointType;
    private int serverType;
    private UserInfoParams user;

    public List<NewGeneralInfo> getBattleGenerals() {
        return this.battleGenerals;
    }

    public void setBattleGenerals(List<NewGeneralInfo> list) {
        this.battleGenerals = list;
    }

    public int getPointId() {
        return this.pointId;
    }

    public void setPointId(int i) {
        this.pointId = i;
    }

    public List<ArmysParams> getArms() {
        return this.arms;
    }

    public void setArms(List<ArmysParams> list) {
        this.arms = list;
    }

    public UserInfoParams getUser() {
        return this.user;
    }

    public void setUser(UserInfoParams userInfoParams) {
        this.user = userInfoParams;
    }

    public int getPointType() {
        return this.pointType;
    }

    public void setPointType(int i) {
        this.pointType = i;
    }

    public boolean isTreasureMap() {
        return this.isTreasureMap;
    }

    public void setTreasureMap(boolean z) {
        this.isTreasureMap = z;
    }

    public int getCkf() {
        return this.ckf;
    }

    public void setCkf(int i) {
        this.ckf = i;
    }

    public int getServerType() {
        return this.serverType;
    }

    public void setServerType(int i) {
        this.serverType = i;
    }

    public List<DragonFightParams> getDefDrag() {
        return this.defDrag;
    }

    public void setDefDrag(List<DragonFightParams> list) {
        this.defDrag = list;
    }
}
