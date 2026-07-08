package com.elex.ecg.chatui.chat.model;

/* JADX INFO: loaded from: classes3.dex */
public class ChatExtra {
    protected int duration;
    protected String fileMd5;
    protected String mediaUrl;
    protected int post;
    protected String userLang;

    public ChatExtra(String str, int i) {
        this.userLang = str;
        this.post = i;
    }

    public ChatExtra(String str, int i, String str2, String str3, int i2) {
        this(str, i);
        this.mediaUrl = str2;
        this.fileMd5 = str3;
        this.duration = i2;
    }
}
