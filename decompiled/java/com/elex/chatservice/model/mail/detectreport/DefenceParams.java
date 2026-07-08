package com.elex.chatservice.model.mail.detectreport;

import com.elex.chatservice.model.mail.battle.DragonFightParams;
import com.elex.chatservice.model.mail.battle.NewGeneralInfo;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class DefenceParams {
    private boolean about;
    private List<ArmsParams> arms;
    private List<DragonFightParams> defDrag;
    private List<NewGeneralInfo> generalInfo;
    private int total;

    public List<NewGeneralInfo> getGeneralInfo() {
        return this.generalInfo;
    }

    public void setGeneralInfo(List<NewGeneralInfo> list) {
        this.generalInfo = list;
    }

    public int getTotal() {
        return this.total;
    }

    public void setTotal(int i) {
        this.total = i;
    }

    public boolean isAbout() {
        return this.about;
    }

    public void setAbout(boolean z) {
        this.about = z;
    }

    public List<ArmsParams> getArms() {
        return this.arms;
    }

    public void setArms(List<ArmsParams> list) {
        this.arms = list;
    }

    public List<DragonFightParams> getDefDrag() {
        return this.defDrag;
    }

    public void setDefDrag(List<DragonFightParams> list) {
        this.defDrag = list;
    }
}
