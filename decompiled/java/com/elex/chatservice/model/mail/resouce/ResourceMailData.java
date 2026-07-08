package com.elex.chatservice.model.mail.resouce;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.battle.RewardParams;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ResourceMailData extends MailData {
    private List<ResourceMailContents> collect;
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

    public List<ResourceMailContents> getCollect() {
        return this.collect;
    }

    public void setCollect(List<ResourceMailContents> list) {
        this.collect = list;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        RewardParams rewardParams;
        super.parseContents();
        if (getContents().equals("")) {
            return;
        }
        try {
            this.collect = new ArrayList();
            ResourceMailContents resourceMailContents = (ResourceMailContents) JSON.parseObject(getContents(), ResourceMailContents.class);
            if (resourceMailContents == null) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_108896);
            } else {
                resourceMailContents.setUid(getUid());
                resourceMailContents.setCreateTime(String.valueOf(getCreateTime()));
                this.collect.add(resourceMailContents);
                this.hasMailOpend = true;
                if (this.needParseByForce) {
                    return;
                }
                if (resourceMailContents.getReward() != null && resourceMailContents.getReward().size() > 0 && (rewardParams = resourceMailContents.getReward().get(0)) != null) {
                    int t = rewardParams.getT();
                    int v = rewardParams.getV();
                    this.contentText = "[" + ((String) JniController.getInstance().excuteJNIMethod("getPicByType", new Object[]{Integer.valueOf(t), Integer.valueOf(v)})) + "] + " + MathUtil.getFormatNumber(v);
                } else {
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_108896);
                }
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[ResourceMailContents parseContents error]: contents:" + getContents());
        }
    }
}
