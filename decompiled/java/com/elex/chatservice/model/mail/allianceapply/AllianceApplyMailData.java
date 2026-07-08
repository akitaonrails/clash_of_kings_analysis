package com.elex.chatservice.model.mail.allianceapply;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import io.branch.referral.Branch;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceApplyMailData extends MailData {
    private AllianceApplyMailContents detail;

    public AllianceApplyMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(AllianceApplyMailContents allianceApplyMailContents) {
        this.detail = allianceApplyMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
        if (this.needParseByForce && !getContents().equals("")) {
            try {
                this.detail = (AllianceApplyMailContents) JSON.parseObject(getContents(), AllianceApplyMailContents.class);
                this.hasMailOpend = true;
            } catch (Exception unused) {
                LogUtil.trackMessage("[AllianceApplyMailContents parseContents error]: contents:" + getContents());
            }
        }
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void setMailDealStatus() {
        AllianceApplyMailContents allianceApplyMailContents = this.detail;
        if (allianceApplyMailContents != null) {
            allianceApplyMailContents.setDeal(1);
            if (getContents().equals("") || !getContents().contains(Branch.FEATURE_TAG_DEAL)) {
                return;
            }
            setContents(JSON.toJSONString(this.detail));
        }
    }
}
