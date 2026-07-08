package com.elex.ecg.chatui.manager;

import android.text.TextUtils;
import com.elex.ecg.chatui.data.api.FriendApi;
import com.elex.ecg.chatui.data.api.impl.FriendApiImpl;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IFriendList;
import com.elex.ecg.chatui.viewmodel.IFriendListView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem;
import com.elex.ecg.chatui.viewmodel.impl.friend.FriendListItem;
import io.reactivex.Single;
import io.reactivex.functions.Function;
import io.reactivex.subjects.Subject;

/* JADX INFO: loaded from: classes3.dex */
public class FriendManager {
    private FriendApi mApi;

    private static class Instance {
        public static final FriendManager instance = new FriendManager();

        private Instance() {
        }
    }

    public static FriendManager getInstance() {
        return Instance.instance;
    }

    private FriendManager() {
    }

    public void setApi(FriendApi friendApi) {
        this.mApi = friendApi;
    }

    public Subject getFriendSubject() {
        checkApi();
        return this.mApi.getFriendSubject();
    }

    public boolean isCurrentFriend(IFriend iFriend) {
        if (iFriend == null || TextUtils.isEmpty(iFriend.getFriendId())) {
            return false;
        }
        return isCurrentFriend(iFriend.getFriendId());
    }

    public boolean isCurrentFriend(String str) {
        checkApi();
        return this.mApi.isCurrentFriend(str);
    }

    public IFriend getCurrentFriend() {
        checkApi();
        return this.mApi.getCurrentFriend();
    }

    public IFriend getFriend(String str) {
        checkApi();
        return this.mApi.getFriend(str);
    }

    public Single<IFriendListView> querySingleFriendList() {
        checkApi();
        return this.mApi.querySingleFriendList().map(new Function<IFriendList, IFriendListView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.1
            @Override // io.reactivex.functions.Function
            public IFriendListView apply(IFriendList iFriendList) {
                return FriendListItem.wrap(iFriendList);
            }
        });
    }

    public Single<IFriendListView> querySingleNewFriendList() {
        checkApi();
        return this.mApi.querySingleNewFriendList().map(new Function<IFriendList, IFriendListView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.2
            @Override // io.reactivex.functions.Function
            public IFriendListView apply(IFriendList iFriendList) {
                return FriendListItem.wrap(iFriendList, 1);
            }
        });
    }

    public Single<IFriendListView> querySingleShieldFriendList() {
        checkApi();
        return this.mApi.querySingleShieldFriendList().map(new Function<IFriendList, IFriendListView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.3
            @Override // io.reactivex.functions.Function
            public IFriendListView apply(IFriendList iFriendList) {
                return FriendListItem.wrap(iFriendList, 3);
            }
        });
    }

    public Single<IFriendListView> querySingleAllFriendList() {
        checkApi();
        return this.mApi.querySingleAllFriendList().map(new Function<IFriendList, IFriendListView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.4
            @Override // io.reactivex.functions.Function
            public IFriendListView apply(IFriendList iFriendList) {
                return FriendListItem.wrap(iFriendList);
            }
        });
    }

    public Single<IFriendListView> querySingleChoiceFriendList() {
        checkApi();
        return this.mApi.querySingleAllFriendList().map(new Function<IFriendList, IFriendListView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.5
            @Override // io.reactivex.functions.Function
            public IFriendListView apply(IFriendList iFriendList) {
                return FriendListItem.wrap(iFriendList);
            }
        });
    }

    public Single<IFriendView> querySingleFriend(String str) {
        checkApi();
        return this.mApi.querySingleFriend(str).map(new Function<IFriend, IFriendView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.6
            @Override // io.reactivex.functions.Function
            public IFriendView apply(IFriend iFriend) {
                return BaseFriendItem.wrap(iFriend);
            }
        });
    }

    public Single<IFriendView> querySingleFriend(String str, int i) {
        checkApi();
        return this.mApi.querySingleFriend(str, i).map(new Function<IFriend, IFriendView>() { // from class: com.elex.ecg.chatui.manager.FriendManager.7
            @Override // io.reactivex.functions.Function
            public IFriendView apply(IFriend iFriend) {
                return BaseFriendItem.wrap(iFriend);
            }
        });
    }

    public void acceptFriend(String str) {
        checkApi();
        this.mApi.acceptFriend(str);
    }

    public void refuseFriend(String str) {
        checkApi();
        this.mApi.refuseFriend(str);
    }

    public void unShieldFriend(String str) {
        checkApi();
        this.mApi.unShieldFriend(str);
    }

    public void shieldFriend(String str) {
        checkApi();
        this.mApi.shieldFriend(str);
    }

    private void checkApi() {
        if (this.mApi == null) {
            this.mApi = (FriendApiImpl) ChatManager.getApi("FriendApi");
        }
    }
}
