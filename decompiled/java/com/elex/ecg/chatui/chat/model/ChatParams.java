package com.elex.ecg.chatui.chat.model;

/* JADX INFO: loaded from: classes3.dex */
public class ChatParams {
    protected ChatExtra extra;
    protected String msg;
    protected int post;
    protected int type;

    public ChatParams(String str, int i, int i2, ChatExtra chatExtra) {
        this.msg = str;
        this.post = i;
        this.type = i2;
        this.extra = chatExtra;
    }
}
