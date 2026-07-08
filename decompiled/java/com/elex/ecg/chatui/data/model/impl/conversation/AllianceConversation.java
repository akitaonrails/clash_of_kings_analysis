package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceConversation extends BaseConversation {
    public AllianceConversation(ChatChannel chatChannel) {
        this(chatChannel, true);
    }

    public AllianceConversation(ChatChannel chatChannel, boolean z) {
        this(chatChannel, z, false);
    }

    public AllianceConversation(ChatChannel chatChannel, boolean z, boolean z2) {
        super(chatChannel, z, z2);
    }
}
