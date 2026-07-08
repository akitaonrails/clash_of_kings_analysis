package com.elex.chatservice.net;

/* JADX INFO: loaded from: classes3.dex */
public interface IWebSocketStatusListener {
    void onConnectError();

    void onConsoleOutput(String str);

    void onStatus(String str);

    void onStremInput();

    void onTestComplete();
}
