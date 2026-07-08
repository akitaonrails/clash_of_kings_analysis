package com.elex.chatservice.net;

import com.elex.chatservice.view.ChatFragmentNew;

/* JADX INFO: loaded from: classes3.dex */
public class WebSocketStatusHandler implements IWebSocketStatusListener {
    private static WebSocketStatusHandler instance;

    @Override // com.elex.chatservice.net.IWebSocketStatusListener
    public void onConnectError() {
    }

    @Override // com.elex.chatservice.net.IWebSocketStatusListener
    public void onConsoleOutput(String str) {
    }

    @Override // com.elex.chatservice.net.IWebSocketStatusListener
    public void onStremInput() {
    }

    @Override // com.elex.chatservice.net.IWebSocketStatusListener
    public void onTestComplete() {
    }

    public static WebSocketStatusHandler getInstance() {
        if (instance == null) {
            instance = new WebSocketStatusHandler();
        }
        return instance;
    }

    @Override // com.elex.chatservice.net.IWebSocketStatusListener
    public void onStatus(String str) {
        ChatFragmentNew.setConnectionStatus(str);
    }
}
