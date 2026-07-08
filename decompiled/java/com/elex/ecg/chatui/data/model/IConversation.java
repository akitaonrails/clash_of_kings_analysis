package com.elex.ecg.chatui.data.model;

import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.PresetStatement;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IConversation<T> {
    boolean delete();

    boolean deleteEnable();

    List<IFriend> getAtList();

    T getConversation();

    String getDraft();

    List<InputAtContent> getDraftAtList();

    String getId();

    IMessage getLastMessage();

    List<IMessage> getMessages();

    IRecipient getRecipient();

    String getSendHint();

    int getType();

    List<IMessage> getUnhandledRPMessage();

    IMessage getUnreadAtMessage();

    int getUnreadCount();

    IMessage getUnreadMessage();

    boolean hasDraft();

    boolean hasMoreData();

    boolean hasUnhandledRPMessage();

    boolean hasUnread();

    boolean hasUnreadAtMessage();

    boolean isBlock();

    boolean isHornEnable();

    boolean isMod();

    boolean isRedPackageEnable();

    boolean isSendEnable();

    boolean isSingle();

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
