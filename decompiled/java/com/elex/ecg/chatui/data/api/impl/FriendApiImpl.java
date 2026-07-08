package com.elex.ecg.chatui.data.api.impl;

import android.text.TextUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.api.FriendApi;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IFriendList;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import com.elex.ecg.chatui.data.model.impl.friend.FriendList;
import com.elex.ecg.chatui.data.model.impl.friend.ShieldFriend;
import com.elex.ecg.chatui.helper.GameAction;
import io.reactivex.Single;
import io.reactivex.SingleEmitter;
import io.reactivex.SingleOnSubscribe;
import io.reactivex.schedulers.Schedulers;
import io.reactivex.subjects.PublishSubject;
import io.reactivex.subjects.Subject;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class FriendApiImpl implements FriendApi {
    private final Subject<String> mSubject = PublishSubject.create();
    private final FriendApiImplWrapper mWrapper = new FriendApiImplWrapper();

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void destroy() {
    }

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void init() {
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Subject getFriendSubject() {
        return this.mSubject;
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public boolean isCurrentFriend(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return str.equals(UserManager.getInstance().getCurrentUserId());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public IFriend getCurrentFriend() {
        return BaseFriend.wrap(UserManager.getInstance().getCurrentUser());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public boolean isShieldFriend(String str) {
        return isShieldFriendImpl(str);
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public IFriend getFriend(String str) {
        return BaseFriend.wrap(UserManager.getInstance().getUser(str));
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriendList> querySingleFriendList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleFriendList();
        }
        return Single.just(queryFriendListImpl());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriendList> querySingleNewFriendList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleNewFriendList();
        }
        return Single.just(queryNewFriendListImpl());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriendList> querySingleShieldFriendList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleShieldFriendList();
        }
        return Single.just(queryShieldFriendListImpl());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriendList> querySingleAllFriendList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleAllFriendList();
        }
        return Single.just(queryAllFriendListImpl());
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriend> querySingleFriend(String str) {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleFriend(str);
        }
        return Single.just(queryFriendImpl(str));
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public Single<IFriend> querySingleFriend(String str, int i) {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleFriend(str, i);
        }
        return Single.just(queryFriendImpl(str, i));
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public void acceptFriend(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        this.mSubject.onNext(str);
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public void refuseFriend(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        this.mSubject.onNext(str);
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public void unShieldFriend(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        unShieldFriendImpl(str);
        this.mSubject.onNext(str);
    }

    @Override // com.elex.ecg.chatui.data.api.FriendApi
    public void shieldFriend(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        shieldFriendImpl(str);
        this.mSubject.onNext(str);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriendList queryFriendListImpl() {
        HashMap<String, UserInfo> friendMember = UserManager.getInstance().getFriendMember();
        ArrayList arrayList = new ArrayList(friendMember == null ? 0 : friendMember.size());
        if (friendMember != null) {
            Iterator<Map.Entry<String, UserInfo>> it = friendMember.entrySet().iterator();
            while (it.hasNext()) {
                arrayList.add(BaseFriend.wrap(it.next().getValue()));
            }
        }
        return new FriendList(arrayList);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriendList queryNewFriendListImpl() {
        return new FriendList(queryNewFriendImpl());
    }

    private List<IFriend> queryNewFriendImpl() {
        return new ArrayList();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriendList queryShieldFriendListImpl() {
        return new FriendList(queryShieldFriendImpl());
    }

    private List<IFriend> queryShieldFriendImpl() {
        UserInfo user;
        List<String> blockList = UserManager.getInstance().getBlockList();
        if (blockList == null || blockList.isEmpty()) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(blockList.size());
        for (String str : blockList) {
            if (!TextUtils.isEmpty(str) && (user = UserManager.getInstance().getUser(str)) != null) {
                arrayList.add(ShieldFriend.wrapShield(user));
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriendList queryAllFriendListImpl() {
        HashMap<String, UserInfo> friendMember = UserManager.getInstance().getFriendMember();
        int size = friendMember == null ? 0 : friendMember.size();
        List<UserInfo> allianceAtMemberList = UserManager.getInstance().getAllianceAtMemberList();
        int size2 = size + (allianceAtMemberList != null ? allianceAtMemberList.size() : 0);
        ArrayList arrayList = new ArrayList(size2);
        HashSet hashSet = new HashSet(size2);
        if (friendMember != null) {
            for (Map.Entry<String, UserInfo> entry : friendMember.entrySet()) {
                if (entry != null && !TextUtils.isEmpty(entry.getKey()) && entry.getValue() != null) {
                    hashSet.add(entry.getKey());
                    arrayList.add(BaseFriend.wrap(entry.getValue(), true));
                }
            }
        }
        if (allianceAtMemberList != null) {
            for (UserInfo userInfo : allianceAtMemberList) {
                if (userInfo != null && !TextUtils.isEmpty(userInfo.uid) && !hashSet.contains(userInfo.uid)) {
                    hashSet.add(userInfo.uid);
                    arrayList.add(BaseFriend.wrap(userInfo, true));
                }
            }
        }
        hashSet.clear();
        return new FriendList(arrayList);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriend queryFriendImpl(String str) {
        return BaseFriend.wrap(UserManager.getInstance().getUser(str), true);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFriend queryFriendImpl(String str, int i) {
        ChatChannel channel;
        if (i == 3 && (channel = ChannelManager.getInstance().getChannel(ConversationType.toChannelType(i), str)) != null && channel.isUserChatChannel()) {
            return BaseFriend.wrap(UserManager.getInstance().getUser(ChannelManager.getInstance().getActualUidFromChannelId(channel.channelID)), true);
        }
        return null;
    }

    private void unShieldFriendImpl(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        GameAction.unShieldUser(str, str);
    }

    private void shieldFriendImpl(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        GameAction.shieldUser(str, str);
    }

    private boolean isShieldFriendImpl(String str) {
        List<String> blockList;
        if (TextUtils.isEmpty(str) || (blockList = UserManager.getInstance().getBlockList()) == null || blockList.isEmpty()) {
            return false;
        }
        return blockList.contains(str);
    }

    private class FriendApiImplWrapper {
        public FriendApiImplWrapper() {
        }

        public Single<IFriendList> querySingleFriendList() {
            return Single.create(new SingleOnSubscribe<IFriendList>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.1
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriendList> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryFriendListImpl());
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IFriendList> querySingleNewFriendList() {
            return Single.create(new SingleOnSubscribe<IFriendList>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.2
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriendList> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryNewFriendListImpl());
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IFriendList> querySingleShieldFriendList() {
            return Single.create(new SingleOnSubscribe<IFriendList>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.3
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriendList> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryShieldFriendListImpl());
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IFriendList> querySingleAllFriendList() {
            return Single.create(new SingleOnSubscribe<IFriendList>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.4
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriendList> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryAllFriendListImpl());
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IFriend> querySingleFriend(final String str) {
            return Single.create(new SingleOnSubscribe<IFriend>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.5
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriend> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryFriendImpl(str));
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IFriend> querySingleFriend(final String str, final int i) {
            return Single.create(new SingleOnSubscribe<IFriend>() { // from class: com.elex.ecg.chatui.data.api.impl.FriendApiImpl.FriendApiImplWrapper.6
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IFriend> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(FriendApiImpl.this.queryFriendImpl(str, i));
                }
            }).subscribeOn(Schedulers.io());
        }
    }
}
