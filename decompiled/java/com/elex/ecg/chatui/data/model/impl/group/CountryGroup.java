package com.elex.ecg.chatui.data.model.impl.group;

import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class CountryGroup extends BaseGroup {
    @Override // com.elex.ecg.chatui.data.model.IGroup
    public int getType() {
        return 3;
    }

    public CountryGroup(ChatChannel chatChannel) {
        super(chatChannel);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public List<IFriend> getMembers() {
        ArrayList arrayList = new ArrayList();
        List<UserInfo> currentCountryLoadUser = UserManager.getInstance().getCurrentCountryLoadUser();
        if (currentCountryLoadUser != null) {
            Iterator<UserInfo> it = currentCountryLoadUser.iterator();
            while (it.hasNext()) {
                arrayList.add(BaseFriend.wrap(it.next(), true));
            }
        }
        return arrayList;
    }
}
