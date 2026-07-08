package com.elex.ecg.chatui.data.api;

import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IGroupList;
import io.reactivex.Single;
import io.reactivex.subjects.Subject;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface GroupApi extends BaseApi {
    void addMembers(String str, List<String> list);

    void createGroup(List<String> list, int i);

    Subject getGroupSubject();

    void kickMembers(String str, List<String> list);

    Single<IGroup> querySingleGroup(String str, int i);

    Single<IGroupList> querySingleGroupList();

    void quitGroup(String str);

    void renameGroup(String str, String str2);
}
