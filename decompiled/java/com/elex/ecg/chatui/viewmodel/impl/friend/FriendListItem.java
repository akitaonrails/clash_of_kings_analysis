package com.elex.ecg.chatui.viewmodel.impl.friend;

import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IFriendList;
import com.elex.ecg.chatui.viewmodel.IFriendListView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FriendListItem implements IFriendListView {
    private IFriendList friendList;
    private int type;

    public FriendListItem(IFriendList iFriendList) {
        this(iFriendList, 0);
    }

    public FriendListItem(IFriendList iFriendList, int i) {
        this.friendList = iFriendList;
        this.type = i;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendListView
    public boolean hasNewFriend() {
        IFriendList iFriendList = this.friendList;
        if (iFriendList == null) {
            return false;
        }
        return iFriendList.hasNewFriend();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendListView
    public List<IFriendView> getFriendList() {
        if (this.friendList.getFriendList() == null) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(this.friendList.getFriendList().size());
        Iterator<IFriend> it = this.friendList.getFriendList().iterator();
        while (it.hasNext()) {
            arrayList.add(BaseFriendItem.wrap(it.next(), this.type));
        }
        return arrayList;
    }

    public static FriendListItem wrap(IFriendList iFriendList) {
        return wrap(iFriendList, 0);
    }

    public static FriendListItem wrap(IFriendList iFriendList, int i) {
        return new FriendListItem(iFriendList, i);
    }
}
