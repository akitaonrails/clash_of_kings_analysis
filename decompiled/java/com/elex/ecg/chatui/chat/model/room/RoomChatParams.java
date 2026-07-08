package com.elex.ecg.chatui.chat.model.room;

import com.elex.ecg.chatui.chat.model.ChatParams;

/* JADX INFO: loaded from: classes3.dex */
public class RoomChatParams extends ChatParams {
    private String roomId;

    public RoomChatParams(String str, String str2, int i, int i2, RoomChatExtra roomChatExtra) {
        super(str2, i, i2, roomChatExtra);
        this.roomId = str;
    }
}
