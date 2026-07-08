package com.elex.ecg.chatui.data.model.impl.message;

import com.elex.ecg.chatui.data.model.IMessage;
import java.util.Comparator;

/* JADX INFO: loaded from: classes3.dex */
class MessageComparator implements Comparator<IMessage> {
    MessageComparator() {
    }

    @Override // java.util.Comparator
    public int compare(IMessage iMessage, IMessage iMessage2) {
        if (iMessage == null) {
            return iMessage2 == null ? 0 : -1;
        }
        if (iMessage2 != null && iMessage.getTime() <= iMessage2.getTime()) {
            return iMessage.getTime() == iMessage2.getTime() ? 0 : -1;
        }
        return 1;
    }
}
