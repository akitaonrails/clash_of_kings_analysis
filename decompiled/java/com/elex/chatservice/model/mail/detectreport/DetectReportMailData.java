package com.elex.chatservice.model.mail.detectreport;

import com.alibaba.fastjson.JSON;
import com.amazon.identity.auth.device.authorization.RegionUtil;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class DetectReportMailData extends MailData {
    private DetectReportMailContents detail;

    public DetectReportMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(DetectReportMailContents detectReportMailContents) {
        this.detail = detectReportMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        String string;
        super.parseContents();
        String name = "";
        if (getContents().equals("")) {
            return;
        }
        if (getContents().equals(LanguageKeys.MAIL_TITLE_114005)) {
            this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_114102);
            if (StringUtils.isNotEmpty(getFromUser())) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.TIP_DETETCT_DISABLE, getFromUser());
            } else {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_114005);
            }
            DetectReportMailContents detectReportMailContents = new DetectReportMailContents();
            this.detail = detectReportMailContents;
            detectReportMailContents.setContents(getContents());
            this.hasMailOpend = true;
            return;
        }
        try {
            this.detail = (DetectReportMailContents) JSON.parseObject(getContents(), DetectReportMailContents.class);
            this.hasMailOpend = true;
            if (this.detail != null && !this.needParseByForce) {
                int pointType = this.detail.getPointType();
                if (pointType == 10) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_PALACE);
                } else if (pointType == 12) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_CATAPULT);
                } else if (pointType == 14) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_CASTLE_SUCESS);
                } else if (pointType == 23 || pointType == 46) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_BANNER_SUCESS);
                } else {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_SUCESS);
                }
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_SUCESS);
                UserInfoParams user = this.detail.getUser();
                if (user != null) {
                    if (user.getNoDef() == 1) {
                        String abbr = user.getAbbr();
                        String str = StringUtils.isNotEmpty(abbr) ? "(" + abbr + ")" : "";
                        String name2 = user.getName();
                        if (StringUtils.isNotEmpty(name2)) {
                            string = str + name2;
                        } else if (this.detail.getPointType() == 14) {
                            if (user.getCount() > 0) {
                                StringBuilder sb = new StringBuilder();
                                sb.append(str);
                                sb.append(LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_CASTLE, "" + user.getCount()));
                                string = sb.toString();
                            } else {
                                string = str + LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_CASTLE, "1");
                            }
                        } else if (this.detail.getPointType() == 23) {
                            string = str + LanguageManager.getLangByKey("115534");
                        } else {
                            name = str;
                            this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_INFO, name);
                        }
                        name = string;
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_INFO, name);
                    } else {
                        name = user.getName();
                        String abbr2 = user.getAbbr();
                        if (StringUtils.isNotEmpty(abbr2)) {
                            name = "(" + abbr2 + ")" + name;
                        }
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_DETECT_INFO, name);
                    }
                }
                int total = -1;
                int total2 = this.detail.getDefence() != null ? this.detail.getDefence().getTotal() : -1;
                String roundFormatNumber = MathUtil.getRoundFormatNumber(total2);
                String roundFormatNumber2 = MathUtil.getRoundFormatNumber(this.detail.getResource() != null ? (int) (this.detail.getResource().getFood() + this.detail.getResource().getFood_not_collected() + this.detail.getResource().getWood() + this.detail.getResource().getWood_not_collected() + this.detail.getResource().getIron() + this.detail.getResource().getIron_not_collected() + this.detail.getResource().getStone() + this.detail.getResource().getStone_not_collected()) : 0);
                if (this.detail.getRein_about_detail() != null) {
                    if (this.detail.getRein_about() == null) {
                        List<List<ReinAboutDetailParams>> rein_about_detail = this.detail.getRein_about_detail();
                        int count = 0;
                        for (int i = 0; i < rein_about_detail.size(); i++) {
                            List<ReinAboutDetailParams> list = rein_about_detail.get(i);
                            if (list != null && list.size() > 0) {
                                for (int i2 = 0; i2 < list.size(); i2++) {
                                    ReinAboutDetailParams reinAboutDetailParams = list.get(i2);
                                    if (reinAboutDetailParams != null) {
                                        count += reinAboutDetailParams.getCount();
                                    }
                                }
                            }
                        }
                        total = count;
                    } else {
                        total = 0;
                    }
                } else if (this.detail.getRein_about() != null) {
                    total = this.detail.getRein_about().getTotal();
                }
                String roundFormatNumber3 = MathUtil.getRoundFormatNumber(total);
                if (total < 0) {
                    roundFormatNumber3 = RegionUtil.REGION_STRING_NA;
                }
                if (total2 < 0) {
                    roundFormatNumber = RegionUtil.REGION_STRING_NA;
                }
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_132111, roundFormatNumber, roundFormatNumber2, roundFormatNumber3);
                if (this.contentText.length() > 50) {
                    this.contentText = this.contentText.substring(0, 50);
                    this.contentText += "...";
                }
                if (StringUtils.isNotEmpty(name)) {
                    this.contentText = name + "\n" + this.contentText;
                }
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[DetectReportMailContents parseContents error]: contents:" + getContents());
        }
    }
}
