package com.elex.ecg.chatui.viewmodel;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IConversationListView {
    List<IConversationView> getConversions();

    int getUnreadCount();

    boolean hasUnread();
}
