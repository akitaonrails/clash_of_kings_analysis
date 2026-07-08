package com.elex.chatservice.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class InputDraft {
    private String draft;
    private List<InputAtContent> inputAt;

    public String getDraft() {
        return this.draft;
    }

    public void setDraft(String str) {
        this.draft = str;
    }

    public List<InputAtContent> getInputAt() {
        return this.inputAt;
    }

    public void setInputAt(List<InputAtContent> list) {
        this.inputAt = list;
    }
}
