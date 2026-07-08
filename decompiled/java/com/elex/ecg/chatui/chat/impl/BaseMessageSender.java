package com.elex.ecg.chatui.chat.impl;

import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.chat.MessageSender;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseMessageSender implements MessageSender {
    protected void sendMessage(String str) {
        WebSocketManager.getInstance().sendMessage(str);
    }
}
