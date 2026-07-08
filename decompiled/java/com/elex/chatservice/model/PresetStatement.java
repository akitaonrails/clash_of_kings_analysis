package com.elex.chatservice.model;

/* JADX INFO: loaded from: classes3.dex */
public class PresetStatement {
    private final String content;
    private final String dialogId;

    public PresetStatement(String str, String str2) {
        this.dialogId = str;
        this.content = str2;
    }

    public String getDialogId() {
        return this.dialogId;
    }

    public String getContent() {
        return this.content;
    }
}
