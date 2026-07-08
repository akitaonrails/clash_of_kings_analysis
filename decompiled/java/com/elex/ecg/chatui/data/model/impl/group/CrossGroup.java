package com.elex.ecg.chatui.data.model.impl.group;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class CrossGroup extends BaseGroup {
    @Override // com.elex.ecg.chatui.data.model.IGroup
    public int getType() {
        return 5;
    }

    public CrossGroup(ChatChannel chatChannel) {
        super(chatChannel);
    }
}
