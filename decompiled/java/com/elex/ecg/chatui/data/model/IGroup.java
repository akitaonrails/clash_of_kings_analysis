package com.elex.ecg.chatui.data.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IGroup<T> {
    void addMember(String str);

    boolean addMemberEnable();

    void addMembers(List<String> list);

    T getGroup();

    String getGroupId();

    List<IFriend> getMembers();

    String getName();

    int getType();

    boolean hasMember();

    boolean isGlobalChat();

    boolean isLocalChat();

    boolean kickEnable();

    void kickMembers(List<String> list);

    boolean quiteEnable();

    void quiteGroup();

    boolean renameEnable();

    void renameGroup(String str);
}
