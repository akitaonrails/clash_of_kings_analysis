package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class CountryConversion extends BaseConversation {
    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public int getUnreadCount() {
        return 0;
    }

    public CountryConversion(ChatChannel chatChannel) {
        this(chatChannel, true);
    }

    public CountryConversion(ChatChannel chatChannel, boolean z) {
        this(chatChannel, z, false);
    }

    public CountryConversion(ChatChannel chatChannel, boolean z, boolean z2) {
        super(chatChannel, z, z2);
    }
}
