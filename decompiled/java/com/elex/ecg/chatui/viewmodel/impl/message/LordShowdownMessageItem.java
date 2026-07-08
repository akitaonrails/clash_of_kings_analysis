package com.elex.ecg.chatui.viewmodel.impl.message;

import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public class LordShowdownMessageItem extends MessageItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.message.MessageItem, com.chad.library.adapter.base.entity.MultiItemEntity
    public int getItemType() {
        return 12;
    }

    public LordShowdownMessageItem(IMessage iMessage) {
        super(iMessage);
    }
}
