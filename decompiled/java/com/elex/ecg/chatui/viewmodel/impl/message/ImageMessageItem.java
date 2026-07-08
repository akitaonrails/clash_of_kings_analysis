package com.elex.ecg.chatui.viewmodel.impl.message;

import android.text.Spannable;
import android.text.SpannableString;
import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public class ImageMessageItem extends MessageItem {
    public ImageMessageItem(IMessage iMessage) {
        super(iMessage);
    }

    public Spannable getContent() {
        return new SpannableString(this.message.getContent());
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.message.MessageItem, com.chad.library.adapter.base.entity.MultiItemEntity
    public int getItemType() {
        return isLeft() ? 2 : 3;
    }
}
