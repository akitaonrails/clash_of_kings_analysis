package com.elex.ecg.chatui.data.model.impl.friend;

import com.elex.chatservice.model.UserInfo;

/* JADX INFO: loaded from: classes3.dex */
public class Friend extends BaseFriend {
    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IRequest
    public boolean isAccept() {
        return true;
    }

    public Friend(UserInfo userInfo) {
        super(userInfo);
    }
}
