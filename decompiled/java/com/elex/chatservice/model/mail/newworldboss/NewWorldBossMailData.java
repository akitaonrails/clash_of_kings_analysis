package com.elex.chatservice.model.mail.newworldboss;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.monster.DefParams;
import com.elex.chatservice.util.LogUtil;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.ArrayList;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class NewWorldBossMailData extends MailData {
    private int totalNum;
    private int unread;
    private List<NewWorldBossMailContents> worldbosslist;

    public int getUnread() {
        return this.unread;
    }

    public void setUnread(int i) {
        this.unread = i;
    }

    public int getTotalNum() {
        return this.totalNum;
    }

    public void setTotalNum(int i) {
        this.totalNum = i;
    }

    public List<NewWorldBossMailContents> getWorldbosslist() {
        return this.worldbosslist;
    }

    public void setWorldbosslist(List<NewWorldBossMailContents> list) {
        this.worldbosslist = list;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        DefParams def;
        String str;
        super.parseContents();
        String str2 = "";
        if (getContents().equals("")) {
            return;
        }
        try {
            if (getStatus() == 0) {
                setUnread(1);
            } else {
                setUnread(0);
            }
            setTotalNum(1);
            this.worldbosslist = new ArrayList();
            NewWorldBossMailContents newWorldBossMailContents = (NewWorldBossMailContents) JSON.parseObject(getContents(), NewWorldBossMailContents.class);
            if (newWorldBossMailContents == null) {
                return;
            }
            newWorldBossMailContents.setUid(getUid());
            newWorldBossMailContents.setCreateTime(String.valueOf(getCreateTime()));
            newWorldBossMailContents.setType(getType());
            this.worldbosslist.add(newWorldBossMailContents);
            this.hasMailOpend = true;
            if (newWorldBossMailContents == null || this.needParseByForce || (def = newWorldBossMailContents.getDef()) == null) {
                return;
            }
            if (StringUtils.isNotEmpty(def.getId())) {
                str2 = (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{def.getId()});
                str = (String) JniController.getInstance().excuteJNIMethod("getPropById", new Object[]{def.getId(), FirebaseAnalytics.Param.LEVEL});
            } else {
                str = "";
            }
            this.contentText = (str2 + " Lv.") + str;
            this.contentText += "  ";
            if (this.contentText.length() > 50) {
                this.contentText = this.contentText.substring(0, 50);
                this.contentText += "...";
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[MonsterMailData parseContents error]: contents:" + getContents());
        }
    }
}
