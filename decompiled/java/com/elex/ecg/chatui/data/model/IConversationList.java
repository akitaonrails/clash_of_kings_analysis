package com.elex.ecg.chatui.data.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IConversationList {
    List<IConversation> getConversions();

    int getUnreadCount();

    boolean hasUnread();
}
