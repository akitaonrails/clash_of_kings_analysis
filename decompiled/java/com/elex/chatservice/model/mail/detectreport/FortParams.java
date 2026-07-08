package com.elex.chatservice.model.mail.detectreport;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FortParams {
    private boolean about;
    private List<ArmsParams> forts;
    private int total;

    public int getTotal() {
        return this.total;
    }

    public void setTotal(int i) {
        this.total = i;
    }

    public boolean isAbout() {
        return this.about;
    }

    public void setAbout(boolean z) {
        this.about = z;
    }

    public List<ArmsParams> getForts() {
        return this.forts;
    }

    public void setForts(List<ArmsParams> list) {
        this.forts = list;
    }
}
