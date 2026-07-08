package com.elex.chatservice.model.mail.reputation;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ReputationMailData extends MailData {
    private List<MailData> mailArr;
    private int totalNum;
    private int unread;

    public List<MailData> getMailArr() {
        return this.mailArr;
    }

    public void setMailArr(List<MailData> list) {
        this.mailArr = list;
    }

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

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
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
            this.mailArr = new ArrayList();
            MailData mailData = (MailData) JSON.parseObject(getContents(), MailData.class);
            if (mailData == null) {
                return;
            }
            mailData.setUid(getUid());
            mailData.setCreateTime(getCreateTime());
            mailData.setType(getType());
            this.mailArr.add(mailData);
            this.hasMailOpend = true;
            if (mailData != null && !this.needParseByForce) {
                this.contentText = "";
                this.contentText += "  ";
                this.contentText += LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105117);
                if (this.contentText.length() > 50) {
                    this.contentText = this.contentText.substring(0, 50);
                    this.contentText += "...";
                }
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[MonsterMailData parseContents error]: contents:" + getContents());
        }
    }
}
