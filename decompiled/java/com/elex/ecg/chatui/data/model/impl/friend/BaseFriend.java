package com.elex.ecg.chatui.data.model.impl.friend;

import android.text.TextUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.manager.GroupManager;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseFriend implements IFriend<UserInfo> {
    protected UserInfo friend;

    @Override // com.elex.ecg.chatui.data.model.IRequest
    public void acceptFriend() {
    }

    @Override // com.elex.ecg.chatui.data.model.IRequest
    public boolean isAccept() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IShield
    public boolean isShield() {
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.IRequest
    public void refuseFriend() {
    }

    @Override // com.elex.ecg.chatui.data.model.IShield
    public void shieldFriend() {
    }

    @Override // com.elex.ecg.chatui.data.model.IShield
    public void unShieldFriend() {
    }

    public BaseFriend(UserInfo userInfo) {
        this.friend = userInfo;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.IFriend
    public UserInfo getFriend() {
        return this.friend;
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public String getFriendId() {
        UserInfo userInfo = this.friend;
        if (userInfo == null) {
            return null;
        }
        return userInfo.uid;
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public String getName() {
        UserInfo userInfo = this.friend;
        if (userInfo == null) {
            return "";
        }
        if (!TextUtils.isEmpty(userInfo.userName) && SwitchManager.isDisable(Constant.CHAT_USER_NAME_NOT_OPT)) {
            StringBuilder sb = new StringBuilder();
            if (!TextUtils.isEmpty(this.friend.asn)) {
                sb.append("(");
                sb.append(this.friend.asn);
                sb.append(")");
            }
            sb.append(this.friend.userName);
            return sb.toString();
        }
        String nameStr = UserManager.getInstance().getNameStr(this.friend.uid);
        if (TextUtils.isEmpty(this.friend.asn)) {
            return nameStr;
        }
        return "(" + this.friend.asn + ")" + nameStr;
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public String getName(boolean z) {
        if (this.friend == null) {
            return "";
        }
        return UserManager.getInstance().getNameStr(this.friend.uid);
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public boolean isSVip() {
        UserInfo userInfo = this.friend;
        if (userInfo == null) {
            return false;
        }
        return userInfo.isSVIP();
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public String getVip() {
        UserInfo userInfo = this.friend;
        if (userInfo == null) {
            return null;
        }
        if (userInfo.isSVIP()) {
            return this.friend.getSVipLevel() + "";
        }
        if (!this.friend.isVIP()) {
            return null;
        }
        return this.friend.getVipLevel() + "";
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public int getKnightLevel() {
        return this.friend.knightLevel;
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public int getKnightSubLevel() {
        return this.friend.knightSubLevel;
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public boolean isNpc() {
        UserInfo userInfo = this.friend;
        if (userInfo == null) {
            return false;
        }
        return userInfo.isNpc();
    }

    @Override // com.elex.ecg.chatui.data.model.IFriend
    public void createGroup(List<String> list, int i) {
        if (list == null || list.isEmpty()) {
            return;
        }
        GroupManager.getInstance().createGroup(list, i);
    }

    public String toString() {
        return getName();
    }

    public static IFriend wrap(UserInfo userInfo) {
        return wrap(userInfo, false);
    }

    public static IFriend wrap(UserInfo userInfo, boolean z) {
        return z ? new MemberFriend(userInfo) : new Friend(userInfo);
    }

    public static IFriend wrapShield(UserInfo userInfo) {
        return new ShieldFriend(userInfo);
    }
}
