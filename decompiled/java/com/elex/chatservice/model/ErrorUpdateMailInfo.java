package com.elex.chatservice.model;

import com.elex.chatservice.model.mail.MailData;

/* JADX INFO: loaded from: classes3.dex */
public class ErrorUpdateMailInfo {
    private long createTime;
    private MailData mailData;

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public MailData getMailData() {
        return this.mailData;
    }

    public void setMailData(MailData mailData) {
        this.mailData = mailData;
    }
}
