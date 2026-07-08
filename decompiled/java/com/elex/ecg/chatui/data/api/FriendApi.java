package com.elex.ecg.chatui.data.api;

import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IFriendList;
import io.reactivex.Single;
import io.reactivex.subjects.Subject;

/* JADX INFO: loaded from: classes3.dex */
public interface FriendApi extends BaseApi {
    void acceptFriend(String str);

    IFriend getCurrentFriend();

    IFriend getFriend(String str);

    Subject getFriendSubject();

    boolean isCurrentFriend(String str);

    boolean isShieldFriend(String str);

    Single<IFriendList> querySingleAllFriendList();

    Single<IFriend> querySingleFriend(String str);

    Single<IFriend> querySingleFriend(String str, int i);

    Single<IFriendList> querySingleFriendList();

    Single<IFriendList> querySingleNewFriendList();

    Single<IFriendList> querySingleShieldFriendList();

    void refuseFriend(String str);

    void shieldFriend(String str);

    void unShieldFriend(String str);
}
