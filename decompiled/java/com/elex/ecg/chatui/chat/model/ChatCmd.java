package com.elex.ecg.chatui.chat.model;

/* JADX INFO: loaded from: classes3.dex */
public class ChatCmd {
    protected String cmd;
    protected ChatParams params;
    protected long sendTime;

    public ChatCmd(String str, long j, ChatParams chatParams) {
        this.cmd = str;
        this.sendTime = j;
        this.params = chatParams;
    }
}
