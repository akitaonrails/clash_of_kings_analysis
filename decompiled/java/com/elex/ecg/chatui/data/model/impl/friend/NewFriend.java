package com.elex.ecg.chatui.data.model.impl.friend;

import com.elex.chatservice.model.UserInfo;
import com.elex.ecg.chatui.manager.FriendManager;

/* JADX INFO: loaded from: classes3.dex */
public class NewFriend extends BaseFriend {
    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IRequest
    public boolean isAccept() {
        return false;
    }

    public NewFriend(UserInfo userInfo) {
        super(userInfo);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IRequest
    public void acceptFriend() {
        FriendManager.getInstance().acceptFriend(getFriendId());
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IRequest
    public void refuseFriend() {
        FriendManager.getInstance().refuseFriend(getFriendId());
    }
}
