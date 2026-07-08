package com.elex.chatservice.model.mail.worldexplore;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.facebook.internal.security.CertificateUtil;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes3.dex */
public class WorldExploreMailData extends MailData {
    private ExploreMailContents detail;

    public ExploreMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(ExploreMailContents exploreMailContents) {
        this.detail = exploreMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        boolean z;
        boolean z2;
        int i;
        super.parseContents();
        if (getContents().equals("")) {
            return;
        }
        try {
            this.detail = (ExploreMailContents) JSON.parseObject(getContents(), ExploreMailContents.class);
            this.hasMailOpend = true;
            if (this.detail != null && !this.needParseByForce) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_WORLDEXPLORE);
                String str = Marker.ANY_NON_NULL_MARKER;
                if (this.detail.getReward() != null) {
                    z = false;
                    for (int i2 = 0; i2 < this.detail.getReward().size(); i2++) {
                        ExporeRewardParams exporeRewardParams = this.detail.getReward().get(i2);
                        if (exporeRewardParams != null) {
                            int value = exporeRewardParams.getValue();
                            if (exporeRewardParams.getType() == 6) {
                                str = str + MathUtil.getFormatNumber(value);
                                z = true;
                            }
                        }
                    }
                } else {
                    z = false;
                }
                if (StringUtils.isNotEmpty(this.detail.getTrap())) {
                    z2 = false;
                    i = 0;
                    for (String str2 : this.detail.getTrap().split(",")) {
                        if (StringUtils.isNotEmpty(str2)) {
                            String[] strArrSplit = str2.split(CertificateUtil.DELIMITER);
                            if (strArrSplit.length == 2 && StringUtils.isNotEmpty(strArrSplit[1]) && StringUtils.isNumeric(strArrSplit[1])) {
                                i += Integer.parseInt(strArrSplit[1]);
                            }
                            z2 = true;
                        }
                    }
                } else {
                    z2 = false;
                    i = 0;
                }
                if (z && z2) {
                    this.contentText = "EXP" + str + "  " + LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105019) + " " + MathUtil.getFormatNumber(i);
                } else if (z) {
                    this.contentText = "EXP" + str;
                } else if (z2) {
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105019) + " " + MathUtil.getFormatNumber(i);
                }
                if (this.contentText.length() > 50) {
                    this.contentText = this.contentText.substring(0, 50);
                    this.contentText += "...";
                }
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[ExploreMailContents parseContents error]: contents:" + getContents());
        }
    }
}
