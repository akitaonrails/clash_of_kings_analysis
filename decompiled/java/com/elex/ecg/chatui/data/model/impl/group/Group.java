package com.elex.ecg.chatui.data.model.impl.group;

import com.elex.chatservice.model.ChatChannel;

/* JADX INFO: loaded from: classes3.dex */
public class Group extends BaseGroup {
    @Override // com.elex.ecg.chatui.data.model.IGroup
    public int getType() {
        return 0;
    }

    public Group(ChatChannel chatChannel) {
        super(chatChannel);
    }
}
