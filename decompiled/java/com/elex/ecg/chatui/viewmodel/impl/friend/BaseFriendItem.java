package com.elex.ecg.chatui.viewmodel.impl.friend;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.helper.AvatarHelper;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.IChatSettingView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseFriendItem implements IFriendView<IFriend> {
    public static final int TYPE_ADD = 4;
    public static final int TYPE_DEFAULT = 0;
    public static final int TYPE_GROUP = 2;
    public static final int TYPE_KICK = 5;
    public static final int TYPE_NEW_FRIEND = 1;
    public static final int TYPE_SHIELD = 3;
    protected IFriend friend;
    public int kickState;
    protected int type;

    @Override // com.elex.ecg.chatui.viewmodel.INewFriendView
    public void acceptFriend() {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public boolean dividerEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public int getButtonBackground() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public String getButtonName() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public Spannable getContent() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public String getDescription() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IChatSettingListView
    public List<IChatSettingView> getSettings() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public boolean hasButton() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public boolean hasContent() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IChatSettingListView
    public boolean hasSetting() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.INewFriendView
    public boolean isAccept() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IShieldFriendView
    public boolean isShield() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.INewFriendView
    public void refuseFriend() {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IShieldFriendView
    public void shieldFriend() {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IShieldFriendView
    public void unShieldFriend() {
    }

    public BaseFriendItem(IFriend iFriend) {
        this(iFriend, 0);
    }

    public BaseFriendItem(IFriend iFriend, int i) {
        this.friend = iFriend;
        this.type = i;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public IFriend getFriend() {
        return this.friend;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public Spannable getTitle() {
        IFriend iFriend = this.friend;
        if (iFriend == null || TextUtils.isEmpty(iFriend.getName())) {
            return new SpannableString("");
        }
        return new SpannableString(this.friend.getName());
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public void createGroup(List<String> list, int i) {
        IFriend iFriend = this.friend;
        if (iFriend != null) {
            iFriend.createGroup(list, i);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public boolean isNewFriend() {
        return this.type == 1;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public boolean isGroupChat() {
        return this.type == 2;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IFriendView
    public boolean isShieldFriend() {
        return this.type == 3;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            AvatarHelper.setAvatarWithKickState(avatarView, this.friend, this.kickState);
        }
    }

    public static BaseFriendItem wrap(IFriend iFriend) {
        return wrap(iFriend, 0);
    }

    public static BaseFriendItem wrap(IFriend iFriend, int i) {
        if (i == 1) {
            return new NewFriendItem(iFriend);
        }
        if (i == 3) {
            return new ShieldFriendItem(iFriend);
        }
        return new FriendItem(iFriend);
    }

    public static class GroupSpecialItem extends BaseFriendItem {
        public GroupSpecialItem() {
            super(null, 2);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey("132515"));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public boolean dividerEnable() {
            return ChatUIManager.enableChatUIV2();
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_group_chat);
            }
        }
    }

    public static class NewFriendSpecialItem extends BaseFriendItem {
        public NewFriendSpecialItem() {
            super(null, 1);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey(LanguageKey.KEY_NEW_FRIEND));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_new_friend);
            }
        }
    }

    public static class ShieldFriendSpecialItem extends BaseFriendItem {
        public ShieldFriendSpecialItem() {
            super(null, 3);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey(LanguageKey.KEY_SHIELD_LIST));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public boolean dividerEnable() {
            return !ChatUIManager.enableChatUIV2();
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_shield_list);
            }
        }
    }

    public static class AddMemberItem extends BaseFriendItem {
        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public boolean dividerEnable() {
            return true;
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void showPlayer() {
        }

        public AddMemberItem() {
            super(null, 4);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_group_chat_add_user);
            }
        }
    }

    public static class KickMemberItem extends BaseFriendItem {
        private boolean isKickState;

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView
        public boolean dividerEnable() {
            return true;
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void showPlayer() {
        }

        public KickMemberItem() {
            super(null, 5);
            this.isKickState = false;
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(this.kickState == 0 ? R.drawable.ecgnc_icon_group_chat_kick_user : R.drawable.ecgnc_icon_group_chat_kick_user_selected);
            }
        }

        public void updateKickState() {
            this.isKickState = !this.isKickState;
        }

        public boolean isKickState() {
            return this.isKickState;
        }
    }
}
