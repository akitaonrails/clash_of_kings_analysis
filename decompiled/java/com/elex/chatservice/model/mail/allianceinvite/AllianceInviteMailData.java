package com.elex.chatservice.model.mail.allianceinvite;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import io.branch.referral.Branch;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceInviteMailData extends MailData {
    private AllianceInviteMailContents detail;

    public AllianceInviteMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(AllianceInviteMailContents allianceInviteMailContents) {
        this.detail = allianceInviteMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
        if (getContents().equals("")) {
            return;
        }
        try {
            this.detail = (AllianceInviteMailContents) JSON.parseObject(getContents(), AllianceInviteMailContents.class);
            this.hasMailOpend = true;
        } catch (Exception unused) {
            LogUtil.trackMessage("[RefuseAllReplyMailData parseContents error]: contents:" + getContents());
        }
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void setMailDealStatus() {
        AllianceInviteMailContents allianceInviteMailContents = this.detail;
        if (allianceInviteMailContents != null) {
            allianceInviteMailContents.setDeal(1);
            if (getContents().equals("") || !getContents().contains(Branch.FEATURE_TAG_DEAL)) {
                return;
            }
            setContents(JSON.toJSONString(this.detail));
        }
    }
}
