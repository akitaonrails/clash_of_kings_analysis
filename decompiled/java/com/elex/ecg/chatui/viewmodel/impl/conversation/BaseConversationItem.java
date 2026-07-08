package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.PresetStatement;
import com.elex.chatservice.model.TimeManager;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.AvatarHelper;
import com.elex.ecg.chatui.helper.TipMessageHelper;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.MessageItem;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseConversationItem implements IConversationView {
    protected IConversation conversation;
    protected boolean dividerEnable;

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isAlliance() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isSystem() {
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
    }

    public BaseConversationItem(IConversation iConversation) {
        this(iConversation, false);
    }

    public BaseConversationItem(IConversation iConversation, boolean z) {
        this.conversation = iConversation;
        this.dividerEnable = z;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public IConversation getConversation() {
        return this.conversation;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        IConversation iConversation = this.conversation;
        if (iConversation == null || iConversation.getRecipient() == null || TextUtils.isEmpty(this.conversation.getRecipient().getName())) {
            return null;
        }
        if (FriendManager.getInstance().isCurrentFriend(this.conversation.getRecipient().getRecipientId())) {
            return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE));
        }
        return new SpannableString(this.conversation.getRecipient().getName());
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getContent() {
        IConversation iConversation = this.conversation;
        if (iConversation == null || iConversation.getLastMessage() == null) {
            return new SpannableString("");
        }
        return new SpannableString("");
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasUnread() {
        return getUnreadCount() > 0;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasUnhandledRP() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return false;
        }
        return iConversation.hasUnhandledRPMessage();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public int getUnreadCount() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return 0;
        }
        return iConversation.getUnreadCount();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public IMessage getUnreadMessage() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.getUnreadMessage();
        }
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IMessage> getUnhandledRPMessage() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.getUnhandledRPMessage();
        }
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasMoreData() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return false;
        }
        return iConversation.hasMoreData();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean hasDraft() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return false;
        }
        return iConversation.hasDraft();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getDraft() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return null;
        }
        return iConversation.getDraft();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<InputAtContent> getDraftAtList() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return null;
        }
        return iConversation.getDraftAtList();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void saveDraft(String str, List list) {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return;
        }
        iConversation.saveDraft(str, list);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IFriend> getAtList() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return new ArrayList();
        }
        return iConversation.getAtList();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getTime() {
        IConversation iConversation = this.conversation;
        if (iConversation == null || iConversation.getLastMessage() == null) {
            return null;
        }
        return TimeManager.getReadableTime(this.conversation.getLastMessage().getTime() * 1000);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public List<IMessageView> getMessages() {
        ArrayList arrayList = new ArrayList();
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return arrayList;
        }
        IMessage iMessage = null;
        for (IMessage iMessage2 : iConversation.getMessages()) {
            IMessageView iMessageViewWrap = MessageItem.wrap(iMessage2);
            boolean zIsShowTimeTip = TipMessageHelper.isShowTimeTip(iMessage2, iMessage);
            iMessageViewWrap.setShowTimeTip(zIsShowTimeTip);
            arrayList.add(iMessageViewWrap);
            if (zIsShowTimeTip) {
                iMessage = iMessage2;
            }
        }
        return arrayList;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean dividerEnable() {
        return this.dividerEnable;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        AvatarHelper.setAvatar(avatarView, this.conversation);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean markAsRead() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.markAsRead();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean deleteEnable() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return false;
        }
        return iConversation.deleteEnable();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean delete() {
        IConversation iConversation = this.conversation;
        if (iConversation == null) {
            return false;
        }
        return iConversation.delete();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isSendEnable() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.isSendEnable();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isHornEnable() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.isHornEnable();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isVoiceEnable() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.isVoiceEnable();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isRedPackageEnable() {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            return iConversation.isRedPackageEnable();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public String getSendHint() {
        IConversation iConversation = this.conversation;
        return iConversation != null ? iConversation.getSendHint() : "";
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendMessage(String str) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendMessage(str);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendMessage(String str, List list) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendMessage(str, list);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendHornMessage(String str, boolean z) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendHornMessage(str, z);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendHornMessage(String str, List list, boolean z) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendHornMessage(str, list, z);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendEmoji(Emoji emoji) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendEmoji(emoji);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendVoice(String str, int i) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendVoice(str, i);
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationView
    public void sendPresetStatement(PresetStatement presetStatement) {
        IConversation iConversation = this.conversation;
        if (iConversation != null) {
            iConversation.sendPresetStatement(presetStatement);
        }
    }

    public static IConversationView wrap(IConversation iConversation) {
        return wrap(iConversation, false);
    }

    public static IConversationView wrap(IConversation iConversation, boolean z) {
        if (iConversation == null) {
            return null;
        }
        switch (iConversation.getType()) {
            case 0:
                return new SystemItem(iConversation, z);
            case 1:
                return new CountryItem(iConversation, z);
            case 2:
                return new AllianceItem(iConversation, z);
            case 3:
                return new ConversationItem(iConversation, z);
            case 4:
            case 5:
            case 6:
                return new GroupConversationItem(iConversation, z);
            case 7:
            default:
                return new ConversationItem(iConversation, z);
            case 8:
                return new BattleItem(iConversation, z);
            case 9:
                return new KnightTeamItem(iConversation, z);
            case 10:
                return new WorldChpTeamItem(iConversation, z);
        }
    }

    public static IConversationView wrapBlock(List<IConversation> list) {
        return new BlockConversationItem(list);
    }

    public static IConversationView wrapMod(List<IConversation> list) {
        return new ModConversationItem(list);
    }
}
