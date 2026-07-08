package com.elex.ecg.chatui.data.model;

/* JADX INFO: loaded from: classes3.dex */
public interface IMessage<T> extends ITranslate {
    String getContent();

    int getDuration();

    String getErrorCode();

    long getErrorTime();

    String getKnightIcon();

    String getLocalPath();

    String getMd5();

    T getMessage();

    String getMessageId();

    String getNationalFlag();

    IConversation getReceiver();

    IRecipient getRecipient();

    IFriend getSender();

    int getState();

    long getTime();

    int getType();

    String getUrl();

    boolean isClick();

    boolean isEqualsMessage(IMessage iMessage);

    boolean isExpire();

    boolean isReceive();

    boolean isUnhandled();

    boolean isValid();

    void maskAsClick();

    void prepare();
}
