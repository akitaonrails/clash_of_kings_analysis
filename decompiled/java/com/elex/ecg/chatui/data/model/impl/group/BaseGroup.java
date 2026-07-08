package com.elex.ecg.chatui.data.model.impl.group;

import android.text.TextUtils;
import android.util.Log;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import com.elex.ecg.chatui.manager.GroupManager;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseGroup implements IGroup<ChatChannel> {
    private static final String TAG = "BaseGroup";
    public static final int TYPE_ALLIANCE_CHAT = 4;
    public static final int TYPE_COUNTRY_CHAT = 3;
    public static final int TYPE_CROSS_CHAT = 5;
    public static final int TYPE_GLOBAL_CHAT = 2;
    public static final int TYPE_GROUP_CHAT = 0;
    public static final int TYPE_LOCAL_CHAT = 1;
    private ChatChannel channel;

    public BaseGroup(ChatChannel chatChannel) {
        this.channel = chatChannel;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.ecg.chatui.data.model.IGroup
    public ChatChannel getGroup() {
        return this.channel;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public String getGroupId() {
        return this.channel.channelID;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public String getName() {
        ChatChannel chatChannel = this.channel;
        if (chatChannel == null) {
            return null;
        }
        chatChannel.refreshRenderData();
        return this.channel.nameText;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean hasMember() {
        List<IFriend> members = getMembers();
        return (members == null || members.isEmpty()) ? false : true;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public List<IFriend> getMembers() {
        ChatChannel chatChannel = this.channel;
        if (chatChannel == null || chatChannel.memberUidArray.isEmpty()) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        Iterator<String> it = this.channel.memberUidArray.iterator();
        while (it.hasNext()) {
            String next = it.next();
            UserInfo user = UserManager.getInstance().getUser(next);
            if (user != null) {
                arrayList.add(BaseFriend.wrap(user, true));
            } else {
                StringBuilder sb = new StringBuilder("query uid:");
                sb.append(next == null ? Constants.NULL_VERSION_ID : next);
                Log.d(TAG, sb.toString());
                UserManager.checkUser(next, "", 0);
                arrayList.add(BaseFriend.wrap(new UserInfo(next)));
            }
        }
        return arrayList;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean addMemberEnable() {
        return getType() == 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public void addMember(String str) {
        if (TextUtils.isEmpty(str) || !addMemberEnable()) {
            return;
        }
        ArrayList arrayList = new ArrayList();
        arrayList.add(str);
        addMembers(arrayList);
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public void addMembers(List<String> list) {
        if (list == null || list.isEmpty() || !addMemberEnable()) {
            return;
        }
        GroupManager.getInstance().addMembers(getGroupId(), list);
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean renameEnable() {
        return getType() == 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public void renameGroup(String str) {
        if (!renameEnable() || TextUtils.isEmpty(str)) {
            return;
        }
        GroupManager.getInstance().renameGroup(getGroupId(), str);
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean kickEnable() {
        return (getType() != 0 || getGroup() == null || TextUtils.isEmpty(UserManager.getInstance().getCurrentUserId()) || TextUtils.isEmpty(getGroup().roomOwner) || !UserManager.getInstance().getCurrentUserId().equals(getGroup().roomOwner)) ? false : true;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public void kickMembers(List<String> list) {
        if (list == null || list.isEmpty() || !kickEnable()) {
            return;
        }
        GroupManager.getInstance().kickMembers(getGroupId(), list);
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean quiteEnable() {
        return (getType() == 3 || getType() == 4) ? false : true;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public void quiteGroup() {
        if (quiteEnable()) {
            GroupManager.getInstance().quitGroup(getGroupId());
        }
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean isLocalChat() {
        return getType() == 1;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public boolean isGlobalChat() {
        return getType() == 2;
    }

    public static IGroup wrap(ChatChannel chatChannel) {
        switch (ConversationType.wrapConversationType(chatChannel)) {
            case 1:
            case 8:
                return new CountryGroup(chatChannel);
            case 2:
                return new AllianceGroup(chatChannel);
            case 3:
            default:
                return null;
            case 4:
                return new Group(chatChannel);
            case 5:
                return new LocalGroup();
            case 6:
                return new GlobalGroup();
            case 7:
                return new CrossGroup(chatChannel);
        }
    }
}
