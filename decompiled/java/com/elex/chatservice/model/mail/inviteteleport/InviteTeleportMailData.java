package com.elex.chatservice.model.mail.inviteteleport;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import io.branch.referral.Branch;

/* JADX INFO: loaded from: classes3.dex */
public class InviteTeleportMailData extends MailData {
    private InviteTeleportMailContents detail;

    public InviteTeleportMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(InviteTeleportMailContents inviteTeleportMailContents) {
        this.detail = inviteTeleportMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
        if (getContents().equals("")) {
            return;
        }
        try {
            this.detail = (InviteTeleportMailContents) JSON.parseObject(getContents(), InviteTeleportMailContents.class);
            this.hasMailOpend = true;
        } catch (Exception unused) {
            LogUtil.trackMessage("[InviteTeleportMailContents parseContents error]: contents:" + getContents());
        }
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void setMailDealStatus() {
        InviteTeleportMailContents inviteTeleportMailContents = this.detail;
        if (inviteTeleportMailContents != null) {
            inviteTeleportMailContents.setDeal(1);
            if (getContents().equals("") || !getContents().contains(Branch.FEATURE_TAG_DEAL)) {
                return;
            }
            setContents(JSON.toJSONString(this.detail));
        }
    }
}
