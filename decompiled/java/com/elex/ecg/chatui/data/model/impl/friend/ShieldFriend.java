package com.elex.ecg.chatui.data.model.impl.friend;

import com.elex.chatservice.model.UserInfo;
import com.elex.ecg.chatui.manager.FriendManager;

/* JADX INFO: loaded from: classes3.dex */
public class ShieldFriend extends BaseFriend {
    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IShield
    public boolean isShield() {
        return true;
    }

    public ShieldFriend(UserInfo userInfo) {
        super(userInfo);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IFriend
    public String getName() {
        if (this.friend == null) {
            return null;
        }
        return this.friend.userName;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IShield
    public void unShieldFriend() {
        FriendManager.getInstance().unShieldFriend(getFriendId());
    }

    @Override // com.elex.ecg.chatui.data.model.impl.friend.BaseFriend, com.elex.ecg.chatui.data.model.IShield
    public void shieldFriend() {
        FriendManager.getInstance().shieldFriend(getFriendId());
    }
}
