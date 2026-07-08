package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import com.elex.chatservice.R;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ModConversationItem implements IConversationView {
    private List<IConversation> conversations;
    private boolean dividerEnable;

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean delete() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean deleteEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IFriend> getAtList() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getContent() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public IConversation getConversation() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getDraft() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<InputAtContent> getDraftAtList() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IMessageView> getMessages() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getSendHint() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getTime() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IMessage> getUnhandledRPMessage() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public IMessage getUnreadMessage() {
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasDraft() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasMoreData() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasUnhandledRP() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isAlliance() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isHornEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isRedPackageEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isSendEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isSystem() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isVoiceEnable() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean markAsRead() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void saveDraft(String str, List list) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendEmoji(Emoji emoji) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendHornMessage(String str, List list, boolean z) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendHornMessage(String str, boolean z) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendMessage(String str) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendMessage(String str, List list) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendPresetStatement(PresetStatement presetStatement) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendVoice(String str, int i) {
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
    }

    public ModConversationItem(List<IConversation> list) {
        this.conversations = list;
    }

    public ModConversationItem(List<IConversation> list, boolean z) {
        this.conversations = list;
        this.dividerEnable = z;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        return new SpannableString(LanguageManager.getLangKey("132000"));
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasUnread() {
        return getUnreadCount() > 0;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public int getUnreadCount() {
        List<IConversation> list = this.conversations;
        int unreadCount = 0;
        if (list != null && !list.isEmpty()) {
            Iterator<IConversation> it = this.conversations.iterator();
            while (it.hasNext()) {
                unreadCount += it.next().getUnreadCount();
            }
        }
        return unreadCount;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean dividerEnable() {
        return this.dividerEnable;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            avatarView.setIconResource(R.drawable.mail_list_main_icon_mod);
        }
    }
}
