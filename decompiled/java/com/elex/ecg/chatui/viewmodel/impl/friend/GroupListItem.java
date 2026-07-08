package com.elex.ecg.chatui.viewmodel.impl.friend;

import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IGroupList;
import com.elex.ecg.chatui.viewmodel.IGroupListView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.viewmodel.impl.group.BaseGroupItem;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GroupListItem implements IGroupListView {
    private IGroupList groupList;

    private boolean isDividerType(int i) {
        return i == 2 || i == 1;
    }

    public GroupListItem(IGroupList iGroupList) {
        this.groupList = iGroupList;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupListView
    public boolean hasNewGroup() {
        IGroupList iGroupList = this.groupList;
        if (iGroupList == null) {
            return false;
        }
        return iGroupList.hasNewGroup();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupListView
    public List<IGroupView> getGroupList() {
        if (this.groupList.getGroupList() == null) {
            return new ArrayList();
        }
        int size = this.groupList.getGroupList().size();
        ArrayList arrayList = new ArrayList(size);
        int i = 0;
        while (i < size) {
            IGroup iGroup = this.groupList.getGroupList().get(i);
            IGroupView iGroupViewWrap = BaseGroupItem.wrap(iGroup, isDividerEnable(iGroup, i < size + (-1) ? this.groupList.getGroupList().get(i + 1) : null));
            if (iGroupViewWrap != null) {
                arrayList.add(iGroupViewWrap);
            }
            i++;
        }
        return arrayList;
    }

    private boolean isDividerEnable(IGroup iGroup, IGroup iGroup2) {
        return iGroup != null && isDividerType(iGroup.getType()) && (iGroup2 == null || !isDividerType(iGroup2.getType()));
    }

    public static GroupListItem wrap(IGroupList iGroupList) {
        return new GroupListItem(iGroupList);
    }
}
