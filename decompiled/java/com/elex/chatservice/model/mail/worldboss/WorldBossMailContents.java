package com.elex.chatservice.model.mail.worldboss;

import com.elex.chatservice.model.mail.monster.DefParams;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class WorldBossMailContents {
    private List<AttListParams> attList;
    private DefParams def;
    private int isWin;
    private int xy;

    public DefParams getDef() {
        return this.def;
    }

    public void setDef(DefParams defParams) {
        this.def = defParams;
    }

    public List<AttListParams> getAttList() {
        return this.attList;
    }

    public void setAttList(List<AttListParams> list) {
        this.attList = list;
    }

    public int getXy() {
        return this.xy;
    }

    public void setXy(int i) {
        this.xy = i;
    }

    public void setIsWin(int i) {
        this.isWin = i;
    }

    public int getIsWin() {
        return this.isWin;
    }
}
