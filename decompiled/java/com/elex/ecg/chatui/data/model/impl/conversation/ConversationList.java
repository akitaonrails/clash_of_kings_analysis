package com.elex.ecg.chatui.data.model.impl.conversation;

import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IConversationList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ConversationList implements IConversationList {
    private List<IConversation> conversations;

    public ConversationList(List<IConversation> list) {
        BaseConversation.sort(list);
        this.conversations = list;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversationList
    public boolean hasUnread() {
        return getUnreadCount() > 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversationList
    public int getUnreadCount() {
        List<IConversation> list = this.conversations;
        int unreadCount = 0;
        if (list != null && !list.isEmpty()) {
            Iterator<IConversation> it = this.conversations.iterator();
            while (it.hasNext()) {
                unreadCount += it.next().getUnreadCount();
            }
        }
        return unreadCount;
    }

    @Override // com.elex.ecg.chatui.data.model.IConversationList
    public List<IConversation> getConversions() {
        return this.conversations;
    }
}
