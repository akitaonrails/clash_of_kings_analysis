package com.elex.chatservice.model.mail.alliancekickout;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceKickOutMailData extends MailData {
    private AllianceKickOutMailContents detail;

    public AllianceKickOutMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(AllianceKickOutMailContents allianceKickOutMailContents) {
        this.detail = allianceKickOutMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
        if (getContents().equals("")) {
            return;
        }
        try {
            this.detail = (AllianceKickOutMailContents) JSON.parseObject(getContents(), AllianceKickOutMailContents.class);
            this.hasMailOpend = true;
        } catch (Exception unused) {
            LogUtil.trackMessage("[AllianceKickOutMailContents parseContents error]: contents:" + getContents());
        }
    }
}
