package com.elex.ecg.chatui.viewmodel.impl.message;

import android.text.Spannable;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.MemberAttributeHelper;

/* JADX INFO: loaded from: classes3.dex */
public class MemberAttributeItem extends MessageItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.message.MessageItem, com.chad.library.adapter.base.entity.MultiItemEntity
    public int getItemType() {
        return 7;
    }

    public MemberAttributeItem(IMessage iMessage) {
        super(iMessage);
    }

    public Spannable getAttributeTitle() {
        return MemberAttributeHelper.getAttributeTitle(this.message);
    }

    public Spannable getAttributeContent(boolean z) {
        return MemberAttributeHelper.getAttributeContent(this.message, z);
    }
}
