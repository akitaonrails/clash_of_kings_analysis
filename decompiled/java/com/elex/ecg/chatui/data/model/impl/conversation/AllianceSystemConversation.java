package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceSystemConversation extends BaseConversation {
    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public int getType() {
        return 0;
    }

    public AllianceSystemConversation(ChatChannel chatChannel) {
        super(chatChannel);
    }

    public AllianceSystemConversation(ChatChannel chatChannel, boolean z) {
        super(chatChannel, z);
    }

    public AllianceSystemConversation(ChatChannel chatChannel, boolean z, boolean z2) {
        super(chatChannel, z, z2);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation, com.elex.ecg.chatui.data.model.IConversation
    public String getId() {
        return BaseConversation.ID_SYSTEM_ALLIANCE;
    }
}
