package com.elex.ecg.chatui.viewmodel;

import android.text.Spannable;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IConversationView<T extends IConversation> extends IAvatarView {
    boolean delete();

    boolean deleteEnable();

    boolean dividerEnable();

    List<IFriend> getAtList();

    Spannable getContent();

    T getConversation();

    String getDraft();

    List<InputAtContent> getDraftAtList();

    List<IMessageView> getMessages();

    String getSendHint();

    String getTime();

    Spannable getTitle();

    List<IMessage> getUnhandledRPMessage();

    int getUnreadCount();

    IMessage getUnreadMessage();

    boolean hasDraft();

    boolean hasMoreData();

    boolean hasUnhandledRP();

    boolean hasUnread();

    boolean isAlliance();

    boolean isCountry();

    boolean isHornEnable();

    boolean isRedPackageEnable();

    boolean isSendEnable();

    boolean isSystem();

    boolean isVoiceEnable();

    boolean markAsRead();

    void saveDraft(String str, List<InputAtContent> list);

    void sendEmoji(Emoji emoji);

    void sendHornMessage(String str, List<InputAtContent> list, boolean z);

    void sendHornMessage(String str, boolean z);

    void sendMessage(String str);

    void sendMessage(String str, List<InputAtContent> list);

    void sendPresetStatement(PresetStatement presetStatement);

    void sendVoice(String str, int i);
}
