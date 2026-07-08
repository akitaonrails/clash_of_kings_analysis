package com.elex.ecg.chatui.viewmodel.impl.conversation;

import com.elex.ecg.chatui.data.model.IConversation;

/* JADX INFO: loaded from: classes3.dex */
public class KnightTeamItem extends BaseConversationItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return false;
    }

    public KnightTeamItem(IConversation iConversation) {
        super(iConversation);
    }

    public KnightTeamItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }
}
