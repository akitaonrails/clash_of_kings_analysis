package com.elex.ecg.chatui.viewmodel.impl.conversation;

import com.elex.chatservice.R;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class GroupConversationItem extends BaseConversationItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return true;
    }

    public GroupConversationItem(IConversation iConversation) {
        super(iConversation);
    }

    public GroupConversationItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView == null) {
            return;
        }
        int type = getConversation().getType();
        if (5 == type) {
            avatarView.setIconResource(SwitchManager.isDisable(Constant.CHAT_SHOW_USER_FLAGS) ? ImageUtil.getHeadResId(ChatManager.getContext(), "cok_default_flag") : ImageUtil.getHeadResId(ChatManager.getContext(), LanguageManager.getLangImage(ConfigManager.getInstance().gameLang)));
        } else if (6 == type) {
            avatarView.setIconResource(R.drawable.random_global);
        } else {
            super.setAvatar(avatarView);
        }
    }
}
