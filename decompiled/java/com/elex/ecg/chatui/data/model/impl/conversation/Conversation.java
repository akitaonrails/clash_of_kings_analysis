package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class Conversation extends BaseConversation {
    public Conversation(ChatChannel chatChannel) {
        this(chatChannel, true);
    }

    public Conversation(ChatChannel chatChannel, boolean z) {
        this(chatChannel, z, false);
    }

    public Conversation(ChatChannel chatChannel, boolean z, boolean z2) {
        super(chatChannel, z, z2);
    }
}
