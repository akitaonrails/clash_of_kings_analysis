package com.elex.ecg.chatui.viewmodel.impl.friend;

import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.INewFriendView;

/* JADX INFO: loaded from: classes3.dex */
public class NewFriendItem extends BaseFriendItem implements INewFriendView {
    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public boolean hasButton() {
        return true;
    }

    public NewFriendItem(IFriend iFriend) {
        super(iFriend);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.INewFriendView
    public boolean isAccept() {
        if (this.friend == null) {
            return false;
        }
        return this.friend.isAccept();
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.INewFriendView
    public void acceptFriend() {
        if (this.friend == null) {
            return;
        }
        this.friend.acceptFriend();
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.INewFriendView
    public void refuseFriend() {
        if (this.friend == null) {
            return;
        }
        this.friend.refuseFriend();
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public String getButtonName() {
        if (isAccept()) {
            return LanguageManager.getLangKey(LanguageKey.KEY_IGNORE);
        }
        return LanguageManager.getLangKey(LanguageKey.KEY_ACCEPT);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem, com.elex.ecg.chatui.viewmodel.IFriendView, com.elex.ecg.chatui.viewmodel.IButtonView
    public int getButtonBackground() {
        if (getFriend() != null) {
            if (getFriend().isAccept()) {
                return R.drawable.ecg_chatui_button_bg_green;
            }
            return R.drawable.ecg_chatui_button_bg_green;
        }
        return R.drawable.ecg_chatui_button_bg_green;
    }

    public static NewFriendItem wrap(IFriend iFriend) {
        return new NewFriendItem(iFriend);
    }
}
