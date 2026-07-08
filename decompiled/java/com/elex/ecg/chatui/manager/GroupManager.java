package com.elex.ecg.chatui.manager;

import android.text.TextUtils;
import com.elex.ecg.chatui.data.api.GroupApi;
import com.elex.ecg.chatui.data.api.impl.GroupApiImpl;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IGroupList;
import com.elex.ecg.chatui.viewmodel.IGroupListView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.viewmodel.impl.friend.GroupItem;
import com.elex.ecg.chatui.viewmodel.impl.friend.GroupListItem;
import io.reactivex.Single;
import io.reactivex.functions.Function;
import io.reactivex.subjects.Subject;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class GroupManager {
    public static final String ACTION_GROUP_CREATE = "group_create";
    public static final String ACTION_GROUP_INVITE = "group_invite";
    public static final String ACTION_GROUP_KICK = "group_kick";
    public static final String ACTION_GROUP_QUIT = "group_quit";
    public static final String ACTION_GROUP_RENAME = "group_rename";
    public static final String ACTION_NAME = "action_name";
    public static final int CREATE_SCENES_FROM_MAIN = 1;
    public static final int CREATE_SCENES_FROM_ROOM = 3;
    public static final int CREATE_SCENES_FROM_SINGLE = 2;
    public static final String GROUP_ARG_CREATOR = "group_arg_creator";
    public static final String GROUP_ARG_ID = "group_arg_id";
    public static final String GROUP_ARG_MEMBERS = "group_arg_members";
    public static final String GROUP_ARG_NAME = "group_arg_name";
    public static final String GROUP_ARG_TYPE = "group_arg_type";
    private GroupApi mApi;

    private static class Instance {
        public static final GroupManager instance = new GroupManager();

        private Instance() {
        }
    }

    public static GroupManager getInstance() {
        return Instance.instance;
    }

    private GroupManager() {
    }

    public void setApi(GroupApi groupApi) {
        this.mApi = groupApi;
    }

    public boolean isCurrentCreator(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return FriendManager.getInstance().isCurrentFriend(str);
    }

    public Subject<Map<String, String>> getGroupSubject() {
        checkApi();
        return this.mApi.getGroupSubject();
    }

    public Single<IGroupListView> querySingleGroupList() {
        checkApi();
        return this.mApi.querySingleGroupList().map(new Function<IGroupList, IGroupListView>() { // from class: com.elex.ecg.chatui.manager.GroupManager.1
            @Override // io.reactivex.functions.Function
            public IGroupListView apply(IGroupList iGroupList) {
                return GroupListItem.wrap(iGroupList);
            }
        });
    }

    public Single<IGroupView> querySingleGroup(String str, int i) {
        checkApi();
        return this.mApi.querySingleGroup(str, i).map(new Function<IGroup, IGroupView>() { // from class: com.elex.ecg.chatui.manager.GroupManager.2
            @Override // io.reactivex.functions.Function
            public IGroupView apply(IGroup iGroup) {
                return GroupItem.wrap(iGroup);
            }
        });
    }

    public void createGroup(List<String> list, int i) {
        checkApi();
        this.mApi.createGroup(list, i);
    }

    public void renameGroup(String str, String str2) {
        checkApi();
        this.mApi.renameGroup(str, str2);
    }

    public void addMembers(String str, List<String> list) {
        checkApi();
        this.mApi.addMembers(str, list);
    }

    public void kickMembers(String str, List<String> list) {
        checkApi();
        this.mApi.kickMembers(str, list);
    }

    public void quitGroup(String str) {
        checkApi();
        this.mApi.quitGroup(str);
    }

    private void checkApi() {
        if (this.mApi == null) {
            GroupApiImpl groupApiImpl = (GroupApiImpl) ChatManager.getApi("GroupApi");
            this.mApi = groupApiImpl;
            if (groupApiImpl == null) {
                throw new IllegalArgumentException("Api not init");
            }
        }
    }
}
