package com.elex.ecg.chatui.data.api.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.listener.GroupListener;
import com.elex.chatservice.chatui.listener.GroupWrapper;
import com.elex.chatservice.config.CustomItemManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.data.api.GroupApi;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IGroupList;
import com.elex.ecg.chatui.data.model.impl.group.AllianceGroup;
import com.elex.ecg.chatui.data.model.impl.group.BaseGroup;
import com.elex.ecg.chatui.data.model.impl.group.CountryGroup;
import com.elex.ecg.chatui.data.model.impl.group.CrossGroup;
import com.elex.ecg.chatui.data.model.impl.group.GlobalGroup;
import com.elex.ecg.chatui.data.model.impl.group.GroupList;
import com.elex.ecg.chatui.data.model.impl.group.LocalGroup;
import com.elex.ecg.chatui.data.utils.WrapUtils;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.manager.GroupManager;
import io.reactivex.Single;
import io.reactivex.SingleEmitter;
import io.reactivex.SingleOnSubscribe;
import io.reactivex.schedulers.Schedulers;
import io.reactivex.subjects.PublishSubject;
import io.reactivex.subjects.Subject;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class GroupApiImpl implements GroupApi, GroupListener {
    private final Subject<Map<String, String>> mSubject = PublishSubject.create();
    private final GroupApiImplWrapper mWrapper = new GroupApiImplWrapper();

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void init() {
        GroupWrapper.getInstance().registerGroupListener(this);
    }

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void destroy() {
        GroupWrapper.getInstance().removeGroupListener(this);
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public Subject<Map<String, String>> getGroupSubject() {
        return this.mSubject;
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public Single<IGroupList> querySingleGroupList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleGroupList();
        }
        return Single.just(getGroupList());
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public Single<IGroup> querySingleGroup(String str, int i) {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleGroup(str, i);
        }
        return Single.just(getGroup(str, i));
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public void createGroup(List<String> list, int i) {
        createGroupImpl(list, i);
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public void renameGroup(String str, String str2) {
        renameGroupImpl(str, str2);
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public void addMembers(String str, List<String> list) {
        addMembersImpl(str, list);
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public void kickMembers(String str, List<String> list) {
        kickMemberImpl(str, list);
    }

    @Override // com.elex.ecg.chatui.data.api.GroupApi
    public void quitGroup(String str) {
        quitGroupImpl(str);
    }

    @Override // com.elex.chatservice.chatui.listener.GroupListener
    public void onGroupCreate(String str, int i, String str2) {
        HashMap<String, String> actionData = getActionData(str, GroupManager.ACTION_GROUP_CREATE);
        actionData.put(GroupManager.GROUP_ARG_TYPE, String.valueOf(ConversationType.wrapConversationType(i)));
        actionData.put(GroupManager.GROUP_ARG_CREATOR, str2);
        this.mSubject.onNext(actionData);
    }

    @Override // com.elex.chatservice.chatui.listener.GroupListener
    public void onGroupInvite(String str, String str2) {
        this.mSubject.onNext(getActionData(str, GroupManager.ACTION_GROUP_INVITE));
    }

    @Override // com.elex.chatservice.chatui.listener.GroupListener
    public void onGroupRename(String str, String str2) {
        HashMap<String, String> actionData = getActionData(str, GroupManager.ACTION_GROUP_RENAME);
        actionData.put(GroupManager.GROUP_ARG_NAME, str2);
        this.mSubject.onNext(actionData);
    }

    @Override // com.elex.chatservice.chatui.listener.GroupListener
    public void onGroupKick(String str, String str2) {
        HashMap<String, String> actionData = getActionData(str, GroupManager.ACTION_GROUP_KICK);
        actionData.put(GroupManager.GROUP_ARG_MEMBERS, str2);
        this.mSubject.onNext(actionData);
    }

    @Override // com.elex.chatservice.chatui.listener.GroupListener
    public void onGroupQuit(String str) {
        this.mSubject.onNext(getActionData(str, GroupManager.ACTION_GROUP_QUIT));
    }

    private HashMap<String, String> getActionData(String str, String str2) {
        HashMap<String, String> map = new HashMap<>();
        map.put(GroupManager.ACTION_NAME, str2);
        map.put(GroupManager.GROUP_ARG_ID, WrapUtils.wrapGroupId(str));
        return map;
    }

    private void createGroupImpl(List<String> list, int i) {
        if (list == null || list.isEmpty()) {
            return;
        }
        ArrayList<String> arrayList = new ArrayList<>(list);
        arrayList.add(UserManager.getInstance().getCurrentUserId());
        String strCreateNameStr = UserManager.getInstance().createNameStr(arrayList);
        if (ECGUtils.customWebSocketEnable()) {
            WebSocketManager.getInstance().roomGroupCreate(strCreateNameStr, StringUtils.join(arrayList, ","), i);
        } else {
            GameAction.createGroup(strCreateNameStr, arrayList);
        }
    }

    private void renameGroupImpl(String str, String str2) {
        if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            return;
        }
        String strWrapChannelId = WrapUtils.wrapChannelId(str);
        if (ECGUtils.customWebSocketEnable()) {
            WebSocketManager.getInstance().roomGroupModifyName(strWrapChannelId, str2);
        } else {
            GameAction.renameGroup(strWrapChannelId, str2);
        }
    }

    private void addMembersImpl(String str, List<String> list) {
        if (TextUtils.isEmpty(str) || list == null || list.isEmpty()) {
            return;
        }
        String strWrapChannelId = WrapUtils.wrapChannelId(str);
        if (ECGUtils.customWebSocketEnable()) {
            WebSocketManager.getInstance().roomGroupInvite(strWrapChannelId, StringUtils.join(list, ","));
        } else {
            GameAction.addMembers(strWrapChannelId, new ArrayList(list));
        }
    }

    private void kickMemberImpl(String str, List<String> list) {
        if (TextUtils.isEmpty(str) || list == null || list.isEmpty()) {
            return;
        }
        String strWrapChannelId = WrapUtils.wrapChannelId(str);
        if (ECGUtils.customWebSocketEnable()) {
            WebSocketManager.getInstance().roomGroupKick(strWrapChannelId, StringUtils.join(list, ","));
        } else {
            GameAction.kickMembers(strWrapChannelId, new ArrayList(list));
        }
    }

    private void quitGroupImpl(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        String strWrapChannelId = WrapUtils.wrapChannelId(str);
        if (ECGUtils.customWebSocketEnable()) {
            WebSocketManager.getInstance().roomGroupQuit(strWrapChannelId);
        } else {
            GameAction.quitGroup(strWrapChannelId);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IGroupList getGroupList() {
        return new GroupList(getGroupListImpl());
    }

    private List<IGroup> getGroupListImpl() {
        IGroup iGroupWrap;
        ArrayList arrayList = new ArrayList();
        if (CustomItemManager.getInstance().isGlobalEnable()) {
            arrayList.add(new GlobalGroup());
        }
        if (CustomItemManager.getInstance().isLocalEnable()) {
            arrayList.add(new LocalGroup());
        }
        for (ChatChannel chatChannel : ChannelManager.getInstance().getAllMessageChannel()) {
            if (WrapUtils.isGroupChat(chatChannel) && (iGroupWrap = BaseGroup.wrap(chatChannel)) != null) {
                arrayList.add(iGroupWrap);
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IGroup getGroup(String str, int i) {
        if (i == 1) {
            return getCountryGroup();
        }
        if (i == 2) {
            return getAllianceGroup();
        }
        if (i == 6) {
            return getGlobalGroup();
        }
        if (i == 5) {
            return getLocalGroup();
        }
        if (i == 7) {
            return getCrossGroup(str, i);
        }
        if (i == 4) {
            return getGroupImpl(str, i);
        }
        return null;
    }

    private IGroup getGroupImpl(String str, int i) {
        return BaseGroup.wrap(ChannelManager.getInstance().getChannel(ConversationType.toChannelType(i), str));
    }

    public IGroup getCrossGroup(String str, int i) {
        return new CrossGroup(ChannelManager.getInstance().getChannel(ConversationType.toChannelType(i), str));
    }

    private IGroup getCountryGroup() {
        return new CountryGroup(ChannelManager.getInstance().getCountryChannel());
    }

    private IGroup getAllianceGroup() {
        return new AllianceGroup(ChannelManager.getInstance().getAllianceChannel());
    }

    private IGroup getLocalGroup() {
        return new LocalGroup();
    }

    private IGroup getGlobalGroup() {
        return new GlobalGroup();
    }

    private class GroupApiImplWrapper {
        public GroupApiImplWrapper() {
        }

        public Single<IGroupList> querySingleGroupList() {
            return Single.create(new SingleOnSubscribe<IGroupList>() { // from class: com.elex.ecg.chatui.data.api.impl.GroupApiImpl.GroupApiImplWrapper.1
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IGroupList> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(GroupApiImpl.this.getGroupList());
                }
            }).subscribeOn(Schedulers.io());
        }

        public Single<IGroup> querySingleGroup(final String str, final int i) {
            return Single.create(new SingleOnSubscribe<IGroup>() { // from class: com.elex.ecg.chatui.data.api.impl.GroupApiImpl.GroupApiImplWrapper.2
                @Override // io.reactivex.SingleOnSubscribe
                public void subscribe(SingleEmitter<IGroup> singleEmitter) throws Exception {
                    singleEmitter.onSuccess(GroupApiImpl.this.getGroup(str, i));
                }
            }).subscribeOn(Schedulers.io());
        }
    }
}
