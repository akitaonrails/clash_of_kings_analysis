package com.elex.chatservice.model.mail.resourcehelp;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.battle.RewardParams;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ResourceHelpMailData extends MailData {
    private List<ResourceHelpMailContents> collect;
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

    public List<ResourceHelpMailContents> getCollect() {
        return this.collect;
    }

    public void setCollect(List<ResourceHelpMailContents> list) {
        this.collect = list;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        RewardParams rewardParams;
        RewardParams rewardParams2;
        RewardParams rewardParams3;
        super.parseContents();
        String str = "";
        if (getContents().equals("")) {
            return;
        }
        try {
            this.collect = new ArrayList();
            ResourceHelpMailContents resourceHelpMailContents = (ResourceHelpMailContents) JSON.parseObject(getContents(), ResourceHelpMailContents.class);
            if (resourceHelpMailContents == null) {
                return;
            }
            resourceHelpMailContents.setUid(getUid());
            this.totalNum = 1;
            if (getStatus() == 0) {
                this.unread = 1;
            } else {
                this.unread = 0;
            }
            resourceHelpMailContents.setFromName(getFromName());
            resourceHelpMailContents.setCreateTime(String.valueOf(getCreateTime()));
            this.collect.add(resourceHelpMailContents);
            this.hasMailOpend = true;
            if (this.needParseByForce) {
                return;
            }
            ArrayList arrayList = new ArrayList();
            if (resourceHelpMailContents.getReward() != null && resourceHelpMailContents.getReward().size() > 0) {
                RewardParams rewardParams4 = resourceHelpMailContents.getReward().get(0);
                if (rewardParams4 != null) {
                    int t = rewardParams4.getT();
                    int v = rewardParams4.getV();
                    String str2 = (String) JniController.getInstance().excuteJNIMethod("getPicByType", new Object[]{Integer.valueOf(t), Integer.valueOf(v)});
                    if (v > 0) {
                        String formatNumber = MathUtil.getFormatNumber(v);
                        ResourceHelpReward resourceHelpReward = new ResourceHelpReward();
                        resourceHelpReward.setIcon(str2);
                        resourceHelpReward.setNum(formatNumber);
                        arrayList.add(resourceHelpReward);
                        str = "[" + str2 + "] + " + formatNumber;
                    }
                }
                if (resourceHelpMailContents.getReward().size() > 1 && (rewardParams3 = resourceHelpMailContents.getReward().get(1)) != null) {
                    int t2 = rewardParams3.getT();
                    int v2 = rewardParams3.getV();
                    String str3 = (String) JniController.getInstance().excuteJNIMethod("getPicByType", new Object[]{Integer.valueOf(t2), Integer.valueOf(v2)});
                    if (v2 > 0) {
                        String formatNumber2 = MathUtil.getFormatNumber(v2);
                        str = str + " [" + str3 + "] + " + formatNumber2;
                        ResourceHelpReward resourceHelpReward2 = new ResourceHelpReward();
                        resourceHelpReward2.setIcon(str3);
                        resourceHelpReward2.setNum(formatNumber2);
                        arrayList.add(resourceHelpReward2);
                    }
                }
                if (resourceHelpMailContents.getReward().size() > 2 && (rewardParams2 = resourceHelpMailContents.getReward().get(2)) != null) {
                    int t3 = rewardParams2.getT();
                    int v3 = rewardParams2.getV();
                    String str4 = (String) JniController.getInstance().excuteJNIMethod("getPicByType", new Object[]{Integer.valueOf(t3), Integer.valueOf(v3)});
                    if (v3 > 0) {
                        String formatNumber3 = MathUtil.getFormatNumber(v3);
                        str = str + " [" + str4 + "] + " + formatNumber3;
                        ResourceHelpReward resourceHelpReward3 = new ResourceHelpReward();
                        resourceHelpReward3.setIcon(str4);
                        resourceHelpReward3.setNum(formatNumber3);
                        arrayList.add(resourceHelpReward3);
                    }
                }
                if (resourceHelpMailContents.getReward().size() > 3 && (rewardParams = resourceHelpMailContents.getReward().get(3)) != null) {
                    int t4 = rewardParams.getT();
                    int v4 = rewardParams.getV();
                    String str5 = (String) JniController.getInstance().excuteJNIMethod("getPicByType", new Object[]{Integer.valueOf(t4), Integer.valueOf(v4)});
                    if (v4 > 0) {
                        String formatNumber4 = MathUtil.getFormatNumber(v4);
                        str = str + " [" + str5 + "] + " + formatNumber4;
                        ResourceHelpReward resourceHelpReward4 = new ResourceHelpReward();
                        resourceHelpReward4.setIcon(str5);
                        resourceHelpReward4.setNum(formatNumber4);
                        arrayList.add(resourceHelpReward4);
                    }
                }
            }
            this.contentText = str;
            if (MailManager.cocosMailListEnable) {
                try {
                    this.contentText = JSON.toJSONString(arrayList);
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[ResourceHelpMailContents parseContents error]: contents:" + getContents());
        }
    }
}
