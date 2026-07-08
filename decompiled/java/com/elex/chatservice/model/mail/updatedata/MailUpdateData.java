package com.elex.chatservice.model.mail.updatedata;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class MailUpdateData {
    private List<String> delete;
    private List<UpdateParam> update;

    public List<String> getDelete() {
        return this.delete;
    }

    public void setDelete(List<String> list) {
        this.delete = list;
    }

    public List<UpdateParam> getUpdate() {
        return this.update;
    }

    public void setUpdate(List<UpdateParam> list) {
        this.update = list;
    }
}
