package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class CountryItem extends BaseConversationItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return true;
    }

    public CountryItem(IConversation iConversation) {
        super(iConversation);
    }

    public CountryItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        return new SpannableString(LanguageManager.getLangKey("105300"));
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            avatarView.setIconResource(R.drawable.ecgnc_icon_country_channel);
        }
    }
}
