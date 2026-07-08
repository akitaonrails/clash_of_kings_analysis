package com.elex.chatservice.model.mail.monster;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.ArrayList;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MonsterMailData extends MailData {
    private List<MonsterMailContents> monster;
    private int totalNum;
    private int unread;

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

    public List<MonsterMailContents> getMonster() {
        return this.monster;
    }

    public void setMonster(List<MonsterMailContents> list) {
        this.monster = list;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        DefParams def;
        String str;
        char c;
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
            this.monster = new ArrayList();
            MonsterMailContents monsterMailContents = (MonsterMailContents) JSON.parseObject(getContents(), MonsterMailContents.class);
            if (monsterMailContents == null) {
                return;
            }
            monsterMailContents.setUid(getUid());
            monsterMailContents.setCreateTime(Long.toString(getCreateTime()));
            monsterMailContents.setType(getType());
            this.monster.add(monsterMailContents);
            this.hasMailOpend = true;
            if (monsterMailContents == null || this.needParseByForce || (def = monsterMailContents.getDef()) == null) {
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
            if (StringUtils.isNotEmpty(monsterMailContents.getStat())) {
                c = 4;
            } else if (monsterMailContents.getFirstKill() == 1) {
                c = 1;
            } else {
                c = def.getMchp() > 0 ? (char) 2 : (char) 3;
            }
            if (c == 1) {
                this.contentText += LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_103758);
            } else if (c == 2) {
                this.contentText += LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105118);
            } else if (c == 4) {
                this.contentText += LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_103786);
            } else {
                this.contentText += LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105117);
            }
            if (this.contentText.length() > 50) {
                this.contentText = this.contentText.substring(0, 50);
                this.contentText += "...";
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[MonsterMailData parseContents error]: contents:" + getContents());
        }
    }
}
