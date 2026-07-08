package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseGeo;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesPinnedMessage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000B\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\"\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u0081\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000e\u0018\u00010\n\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u000e\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013¢\u0006\u0002\u0010\u0014J\t\u0010(\u001a\u00020\u0003HÆ\u0003J\u000b\u0010)\u001a\u0004\u0018\u00010\u000eHÆ\u0003J\u000b\u0010*\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\t\u0010+\u001a\u00020\u0003HÆ\u0003J\t\u0010,\u001a\u00020\u0003HÆ\u0003J\t\u0010-\u001a\u00020\u0003HÆ\u0003J\t\u0010.\u001a\u00020\bHÆ\u0003J\u0011\u0010/\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\nHÆ\u0003J\u0010\u00100\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0018J\u0011\u00101\u001a\n\u0012\u0004\u0012\u00020\u000e\u0018\u00010\nHÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0010HÆ\u0003J\u0094\u0001\u00103\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\b2\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000e\u0018\u00010\n2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013HÆ\u0001¢\u0006\u0002\u00104J\u0013\u00105\u001a\u0002062\b\u00107\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00108\u001a\u00020\u0003HÖ\u0001J\t\u00109\u001a\u00020\bHÖ\u0001R\u001e\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u0017\u0010\u0018R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001bR\u001e\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000e\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u0016R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010\u001bR\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\"R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010\u001bR\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010%R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010'¨\u0006:"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;", "", "date", "", "fromId", "id", "peerId", "text", "", "attachments", "", "Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachment;", "conversationMessageId", "fwdMessages", "Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;", "geo", "Lcom/vk/sdk/api/base/dto/BaseGeo;", "replyMessage", "keyboard", "Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "(IIIILjava/lang/String;Ljava/util/List;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseGeo;Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;)V", "getAttachments", "()Ljava/util/List;", "getConversationMessageId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDate", "()I", "getFromId", "getFwdMessages", "getGeo", "()Lcom/vk/sdk/api/base/dto/BaseGeo;", "getId", "getKeyboard", "()Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "getPeerId", "getReplyMessage", "()Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;", "getText", "()Ljava/lang/String;", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IIIILjava/lang/String;Ljava/util/List;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseGeo;Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;)Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesPinnedMessage {

    @SerializedName("attachments")
    private final List<MessagesMessageAttachment> attachments;

    @SerializedName("conversation_message_id")
    private final Integer conversationMessageId;

    @SerializedName("date")
    private final int date;

    @SerializedName("from_id")
    private final int fromId;

    @SerializedName("fwd_messages")
    private final List<MessagesForeignMessage> fwdMessages;

    @SerializedName("geo")
    private final BaseGeo geo;

    @SerializedName("id")
    private final int id;

    @SerializedName("keyboard")
    private final MessagesKeyboard keyboard;

    @SerializedName("peer_id")
    private final int peerId;

    @SerializedName("reply_message")
    private final MessagesForeignMessage replyMessage;

    @SerializedName("text")
    private final String text;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final MessagesForeignMessage getReplyMessage() {
        return this.replyMessage;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final MessagesKeyboard getKeyboard() {
        return this.keyboard;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getFromId() {
        return this.fromId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getPeerId() {
        return this.peerId;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getText() {
        return this.text;
    }

    public final List<MessagesMessageAttachment> component6() {
        return this.attachments;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getConversationMessageId() {
        return this.conversationMessageId;
    }

    public final List<MessagesForeignMessage> component8() {
        return this.fwdMessages;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final BaseGeo getGeo() {
        return this.geo;
    }

    public final MessagesPinnedMessage copy(int date, int fromId, int id, int peerId, String text, List<MessagesMessageAttachment> attachments, Integer conversationMessageId, List<MessagesForeignMessage> fwdMessages, BaseGeo geo, MessagesForeignMessage replyMessage, MessagesKeyboard keyboard) {
        Intrinsics.checkNotNullParameter(text, "text");
        return new MessagesPinnedMessage(date, fromId, id, peerId, text, attachments, conversationMessageId, fwdMessages, geo, replyMessage, keyboard);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesPinnedMessage)) {
            return false;
        }
        MessagesPinnedMessage messagesPinnedMessage = (MessagesPinnedMessage) other;
        return this.date == messagesPinnedMessage.date && this.fromId == messagesPinnedMessage.fromId && this.id == messagesPinnedMessage.id && this.peerId == messagesPinnedMessage.peerId && Intrinsics.areEqual(this.text, messagesPinnedMessage.text) && Intrinsics.areEqual(this.attachments, messagesPinnedMessage.attachments) && Intrinsics.areEqual(this.conversationMessageId, messagesPinnedMessage.conversationMessageId) && Intrinsics.areEqual(this.fwdMessages, messagesPinnedMessage.fwdMessages) && Intrinsics.areEqual(this.geo, messagesPinnedMessage.geo) && Intrinsics.areEqual(this.replyMessage, messagesPinnedMessage.replyMessage) && Intrinsics.areEqual(this.keyboard, messagesPinnedMessage.keyboard);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.date * 31) + this.fromId) * 31) + this.id) * 31) + this.peerId) * 31) + this.text.hashCode()) * 31;
        List<MessagesMessageAttachment> list = this.attachments;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        Integer num = this.conversationMessageId;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        List<MessagesForeignMessage> list2 = this.fwdMessages;
        int iHashCode4 = (iHashCode3 + (list2 == null ? 0 : list2.hashCode())) * 31;
        BaseGeo baseGeo = this.geo;
        int iHashCode5 = (iHashCode4 + (baseGeo == null ? 0 : baseGeo.hashCode())) * 31;
        MessagesForeignMessage messagesForeignMessage = this.replyMessage;
        int iHashCode6 = (iHashCode5 + (messagesForeignMessage == null ? 0 : messagesForeignMessage.hashCode())) * 31;
        MessagesKeyboard messagesKeyboard = this.keyboard;
        return iHashCode6 + (messagesKeyboard != null ? messagesKeyboard.hashCode() : 0);
    }

    public String toString() {
        return "MessagesPinnedMessage(date=" + this.date + ", fromId=" + this.fromId + ", id=" + this.id + ", peerId=" + this.peerId + ", text=" + this.text + ", attachments=" + this.attachments + ", conversationMessageId=" + this.conversationMessageId + ", fwdMessages=" + this.fwdMessages + ", geo=" + this.geo + ", replyMessage=" + this.replyMessage + ", keyboard=" + this.keyboard + ')';
    }

    public MessagesPinnedMessage(int i, int i2, int i3, int i4, String text, List<MessagesMessageAttachment> list, Integer num, List<MessagesForeignMessage> list2, BaseGeo baseGeo, MessagesForeignMessage messagesForeignMessage, MessagesKeyboard messagesKeyboard) {
        Intrinsics.checkNotNullParameter(text, "text");
        this.date = i;
        this.fromId = i2;
        this.id = i3;
        this.peerId = i4;
        this.text = text;
        this.attachments = list;
        this.conversationMessageId = num;
        this.fwdMessages = list2;
        this.geo = baseGeo;
        this.replyMessage = messagesForeignMessage;
        this.keyboard = messagesKeyboard;
    }

    public /* synthetic */ MessagesPinnedMessage(int i, int i2, int i3, int i4, String str, List list, Integer num, List list2, BaseGeo baseGeo, MessagesForeignMessage messagesForeignMessage, MessagesKeyboard messagesKeyboard, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, i3, i4, str, (i5 & 32) != 0 ? null : list, (i5 & 64) != 0 ? null : num, (i5 & 128) != 0 ? null : list2, (i5 & 256) != 0 ? null : baseGeo, (i5 & 512) != 0 ? null : messagesForeignMessage, (i5 & 1024) != 0 ? null : messagesKeyboard);
    }

    public final int getDate() {
        return this.date;
    }

    public final int getFromId() {
        return this.fromId;
    }

    public final int getId() {
        return this.id;
    }

    public final int getPeerId() {
        return this.peerId;
    }

    public final String getText() {
        return this.text;
    }

    public final List<MessagesMessageAttachment> getAttachments() {
        return this.attachments;
    }

    public final Integer getConversationMessageId() {
        return this.conversationMessageId;
    }

    public final List<MessagesForeignMessage> getFwdMessages() {
        return this.fwdMessages;
    }

    public final BaseGeo getGeo() {
        return this.geo;
    }

    public final MessagesForeignMessage getReplyMessage() {
        return this.replyMessage;
    }

    public final MessagesKeyboard getKeyboard() {
        return this.keyboard;
    }
}
