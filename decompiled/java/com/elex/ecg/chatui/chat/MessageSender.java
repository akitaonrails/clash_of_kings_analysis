package com.elex.ecg.chatui.chat;

/* JADX INFO: loaded from: classes3.dex */
public interface MessageSender {
    void sendEmoji(String str);

    void sendMessage(String str, String str2, long j, int i, int i2, String str3);

    void sendVoice(String str, String str2, long j, int i, int i2, String str3, String str4, String str5, int i3);
}
