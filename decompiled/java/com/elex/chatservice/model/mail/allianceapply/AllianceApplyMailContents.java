package com.elex.chatservice.model.mail.allianceapply;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceApplyMailContents {
    private String applicantId;
    private String applicantName;
    private String applicantPic;
    private int applicantPicVer;
    private int applicantPower;
    private String contents;
    private int deal;

    public String getApplicantPic() {
        return this.applicantPic;
    }

    public void setApplicantPic(String str) {
        this.applicantPic = str;
    }

    public int getDeal() {
        return this.deal;
    }

    public void setDeal(int i) {
        this.deal = i;
    }

    public String getContents() {
        return this.contents;
    }

    public void setContents(String str) {
        this.contents = str;
    }

    public int getApplicantPicVer() {
        return this.applicantPicVer;
    }

    public void setApplicantPicVer(int i) {
        this.applicantPicVer = i;
    }

    public String getApplicantId() {
        return this.applicantId;
    }

    public void setApplicantId(String str) {
        this.applicantId = str;
    }

    public int getApplicantPower() {
        return this.applicantPower;
    }

    public void setApplicantPower(int i) {
        this.applicantPower = i;
    }

    public String getApplicantName() {
        return this.applicantName;
    }

    public void setApplicantName(String str) {
        this.applicantName = str;
    }
}
