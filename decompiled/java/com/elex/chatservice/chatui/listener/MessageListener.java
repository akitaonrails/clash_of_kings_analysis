package com.elex.chatservice.chatui.listener;

import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;

/* JADX INFO: loaded from: classes.dex */
public interface MessageListener {
    void onLoadMore(ChatChannel chatChannel);

    void onMessageDelete(String str, int i);

    void onMessageSend(ChatChannel chatChannel, MsgItem msgItem);

    void onReceive(ChatChannel chatChannel);

    void onScrollText(MsgItem msgItem);
}
