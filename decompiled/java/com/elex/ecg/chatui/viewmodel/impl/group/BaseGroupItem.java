package com.elex.ecg.chatui.viewmodel.impl.group;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.R;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.helper.AvatarHelper;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.manager.ChatSettingManager;
import com.elex.ecg.chatui.viewmodel.IChatSettingView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem;
import com.elex.ecg.chatui.viewmodel.impl.friend.GroupItem;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseGroupItem implements IGroupView {
    private boolean dividerEnable;
    private IGroup group;

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
    }

    public BaseGroupItem(IGroup iGroup) {
        this(iGroup, false);
    }

    public BaseGroupItem(IGroup iGroup, boolean z) {
        this.group = iGroup;
        this.dividerEnable = z;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public IGroup getGroup() {
        return this.group;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public Spannable getTitle() {
        IGroup iGroup = this.group;
        if (iGroup != null && !TextUtils.isEmpty(iGroup.getName())) {
            return new SpannableString(this.group.getName());
        }
        return new SpannableString("");
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public boolean hasMember() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return false;
        }
        return iGroup.hasMember();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public List<IFriendView> getMembers() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return new ArrayList();
        }
        List<IFriend> members = iGroup.getMembers();
        ArrayList arrayList = new ArrayList();
        Iterator<IFriend> it = members.iterator();
        while (it.hasNext()) {
            arrayList.add(BaseFriendItem.wrap(it.next()));
        }
        return arrayList;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IChatSettingListView
    public boolean hasSetting() {
        List<IChatSettingView> settings = getSettings();
        return (settings == null || settings.isEmpty()) ? false : true;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IChatSettingListView
    public List<IChatSettingView> getSettings() {
        if (this.group == null) {
            return new ArrayList();
        }
        return ChatSettingManager.getInstance().getChatSettings(this.group.getGroupId(), this.group.getType());
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public boolean renameEnable() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return false;
        }
        return iGroup.renameEnable();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public void renameGroup(String str) {
        if (this.group == null || TextUtils.isEmpty(str)) {
            return;
        }
        this.group.renameGroup(str);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public boolean addMemberEnable() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return false;
        }
        return iGroup.addMemberEnable();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public void addMembers(List list) {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return;
        }
        iGroup.addMembers(list);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public void kickMembers(List list) {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return;
        }
        iGroup.kickMembers(list);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public boolean quiteEnable() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return false;
        }
        return iGroup.quiteEnable();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public void quiteGroup() {
        IGroup iGroup = this.group;
        if (iGroup == null) {
            return;
        }
        iGroup.quiteGroup();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IGroupView
    public boolean dividerEnable() {
        return this.dividerEnable;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView == null) {
            return;
        }
        int type = this.group.getType();
        if (1 == type) {
            avatarView.setIconResource(SwitchManager.isDisable(Constant.CHAT_SHOW_USER_FLAGS) ? ImageUtil.getHeadResId(ChatManager.getContext(), "cok_default_flag") : ImageUtil.getHeadResId(ChatManager.getContext(), LanguageManager.getLangImage(ConfigManager.getInstance().gameLang)));
            return;
        }
        if (2 == type) {
            avatarView.setIconResource(R.drawable.random_global);
            return;
        }
        if (3 == type) {
            avatarView.setIconResource(com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_country_channel);
        } else if (4 == type) {
            avatarView.setIconResource(com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_alliance_channel);
        } else {
            AvatarHelper.setAvatar(avatarView, this.group);
        }
    }

    public static IGroupView wrap(IGroup iGroup) {
        if (iGroup == null) {
            return null;
        }
        return new GroupItem(iGroup, false);
    }

    public static IGroupView wrap(IGroup iGroup, boolean z) {
        if (iGroup == null) {
            return null;
        }
        return new GroupItem(iGroup, z);
    }
}
