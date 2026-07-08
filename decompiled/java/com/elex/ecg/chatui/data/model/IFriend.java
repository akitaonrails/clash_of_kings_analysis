package com.elex.ecg.chatui.data.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IFriend<T> extends IShield, IRequest {
    void createGroup(List<String> list, int i);

    T getFriend();

    String getFriendId();

    int getKnightLevel();

    int getKnightSubLevel();

    String getName();

    String getName(boolean z);

    String getVip();

    boolean isNpc();

    boolean isSVip();
}
