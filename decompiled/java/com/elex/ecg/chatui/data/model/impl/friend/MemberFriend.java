package com.elex.ecg.chatui.data.model.impl.friend;

import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;

/* JADX INFO: loaded from: classes3.dex */
public class MemberFriend extends BaseFriend {
    public MemberFriend(UserInfo userInfo) {
        super(userInfo);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IFriend
    public String getName() {
        if (this.friend == null) {
            return "Empire ";
        }
        return UserManager.getInstance().getNameStr(this.friend.uid);
    }
}
