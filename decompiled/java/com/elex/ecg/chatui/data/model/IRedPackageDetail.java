package com.elex.ecg.chatui.data.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IRedPackageDetail {

    public interface IRedPackageFriend<T extends IFriend, R extends IRedPackageDetail> {
        T getFriend();

        int getReceiverCount();

        R getRedPackage();

        long getTime();

        boolean isSender();
    }

    String getId();

    String getItemId();

    int getItemMaxCount();

    int getItemReceivedCount();

    int getReceiveCount();

    int getReceiveMaxCount();

    int getReceivedCount();

    List<IRedPackageFriend> getReceiverList();

    IRedPackageFriend getSender();

    int getStatus();

    int getType();

    boolean hasReceive();

    boolean isValid();
}
