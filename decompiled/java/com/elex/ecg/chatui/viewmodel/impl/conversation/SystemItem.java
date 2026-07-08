package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class SystemItem extends BaseConversationItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isSystem() {
        return true;
    }

    public SystemItem(IConversation iConversation) {
        super(iConversation);
    }

    public SystemItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append(LanguageManager.getLangKey(LanguageKey.KEY_SYSTEM));
        if (this.conversation != null) {
            if (BaseConversation.ID_SYSTEM_COUNTRY.equals(this.conversation.getId())) {
                stringBuffer.append("(").append(LanguageManager.getLangKey("105300")).append(")");
            } else if (BaseConversation.ID_SYSTEM_ALLIANCE.equals(this.conversation.getId())) {
                stringBuffer.append("(").append(LanguageManager.getLangKey(LanguageKey.KEY_ALLIANCE)).append(")");
            }
        }
        return new SpannableString(stringBuffer);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            if (BaseConversation.ID_SYSTEM_COUNTRY.equals(this.conversation.getId())) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_country_channel);
            } else if (BaseConversation.ID_SYSTEM_ALLIANCE.equals(this.conversation.getId())) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_alliance_channel);
            }
        }
    }
}
