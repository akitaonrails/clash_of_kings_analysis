package com.elex.ecg.chatui.chat.impl;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.util.JsonUtils;
import com.elex.ecg.chatui.chat.model.room.RoomChatCmd;
import com.elex.ecg.chatui.chat.model.room.RoomChatExtra;
import com.elex.ecg.chatui.chat.model.room.RoomChatParams;

/* JADX INFO: loaded from: classes3.dex */
public class RoomMessageSender extends BaseMessageSender {
    private static final String TAG = "RoomMessageSender";

    @Override // com.elex.ecg.chatui.chat.MessageSender
    public void sendEmoji(String str) {
    }

    @Override // com.elex.ecg.chatui.chat.MessageSender
    public void sendMessage(String str, String str2, long j, int i, int i2, String str3) {
    }

    @Override // com.elex.ecg.chatui.chat.MessageSender
    public void sendVoice(String str, String str2, long j, int i, int i2, String str3, String str4, String str5, int i3) {
        try {
        } catch (Exception e) {
            e = e;
        }
        try {
            sendMessage(JsonUtils.toJson(new RoomChatCmd(j, new RoomChatParams(str, str2, i, i2, new RoomChatExtra(str3, i, str4, str5, i3)))));
        } catch (Exception e2) {
            e = e2;
            SDKLog.e(TAG, "sendVoice err:", e);
        }
    }
}
