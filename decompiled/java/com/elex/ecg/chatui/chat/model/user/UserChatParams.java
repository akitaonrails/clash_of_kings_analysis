package com.elex.ecg.chatui.chat.model.user;

import com.elex.ecg.chatui.chat.model.ChatParams;

/* JADX INFO: loaded from: classes3.dex */
public class UserChatParams extends ChatParams {
    private String uid;

    public UserChatParams(String str, String str2, int i, int i2, UserChatExtra userChatExtra) {
        super(str2, i, i2, userChatExtra);
        this.uid = str;
    }
}
