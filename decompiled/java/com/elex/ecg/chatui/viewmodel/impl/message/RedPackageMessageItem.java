package com.elex.ecg.chatui.viewmodel.impl.message;

import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageMessageItem extends MessageItem {
    public RedPackageMessageItem(IMessage iMessage) {
        super(iMessage);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.message.MessageItem, com.chad.library.adapter.base.entity.MultiItemEntity
    public int getItemType() {
        return isLeft() ? 4 : 5;
    }
}
