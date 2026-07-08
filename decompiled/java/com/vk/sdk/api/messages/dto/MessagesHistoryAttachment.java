package com.vk.sdk.api.messages.dto;

import com.facebook.share.internal.MessengerShareContentUtility;
import com.google.firebase.messaging.Constants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesHistoryAttachment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\bJ\t\u0010\u0011\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0005HÆ\u0003J\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\fJ8\u0010\u0015\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0016J\u0013\u0010\u0017\u001a\u00020\u00182\b\u0010\u0019\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001a\u001a\u00020\u0005HÖ\u0001J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000f¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesHistoryAttachment;", "", MessengerShareContentUtility.ATTACHMENT, "Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachment;", "messageId", "", "fromId", "forwardLevel", "(Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachment;IILjava/lang/Integer;)V", "getAttachment", "()Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachment;", "getForwardLevel", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getFromId", "()I", "getMessageId", "component1", "component2", "component3", "component4", "copy", "(Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachment;IILjava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesHistoryAttachment;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesHistoryAttachment {

    @SerializedName(MessengerShareContentUtility.ATTACHMENT)
    private final MessagesHistoryMessageAttachment attachment;

    @SerializedName("forward_level")
    private final Integer forwardLevel;

    @SerializedName("from_id")
    private final int fromId;

    @SerializedName(Constants.MessagePayloadKeys.MSGID_SERVER)
    private final int messageId;

    public static /* synthetic */ MessagesHistoryAttachment copy$default(MessagesHistoryAttachment messagesHistoryAttachment, MessagesHistoryMessageAttachment messagesHistoryMessageAttachment, int i, int i2, Integer num, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            messagesHistoryMessageAttachment = messagesHistoryAttachment.attachment;
        }
        if ((i3 & 2) != 0) {
            i = messagesHistoryAttachment.messageId;
        }
        if ((i3 & 4) != 0) {
            i2 = messagesHistoryAttachment.fromId;
        }
        if ((i3 & 8) != 0) {
            num = messagesHistoryAttachment.forwardLevel;
        }
        return messagesHistoryAttachment.copy(messagesHistoryMessageAttachment, i, i2, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesHistoryMessageAttachment getAttachment() {
        return this.attachment;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getMessageId() {
        return this.messageId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getFromId() {
        return this.fromId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getForwardLevel() {
        return this.forwardLevel;
    }

    public final MessagesHistoryAttachment copy(MessagesHistoryMessageAttachment attachment, int messageId, int fromId, Integer forwardLevel) {
        Intrinsics.checkNotNullParameter(attachment, "attachment");
        return new MessagesHistoryAttachment(attachment, messageId, fromId, forwardLevel);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesHistoryAttachment)) {
            return false;
        }
        MessagesHistoryAttachment messagesHistoryAttachment = (MessagesHistoryAttachment) other;
        return Intrinsics.areEqual(this.attachment, messagesHistoryAttachment.attachment) && this.messageId == messagesHistoryAttachment.messageId && this.fromId == messagesHistoryAttachment.fromId && Intrinsics.areEqual(this.forwardLevel, messagesHistoryAttachment.forwardLevel);
    }

    public int hashCode() {
        int iHashCode = ((((this.attachment.hashCode() * 31) + this.messageId) * 31) + this.fromId) * 31;
        Integer num = this.forwardLevel;
        return iHashCode + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "MessagesHistoryAttachment(attachment=" + this.attachment + ", messageId=" + this.messageId + ", fromId=" + this.fromId + ", forwardLevel=" + this.forwardLevel + ')';
    }

    public MessagesHistoryAttachment(MessagesHistoryMessageAttachment attachment, int i, int i2, Integer num) {
        Intrinsics.checkNotNullParameter(attachment, "attachment");
        this.attachment = attachment;
        this.messageId = i;
        this.fromId = i2;
        this.forwardLevel = num;
    }

    public /* synthetic */ MessagesHistoryAttachment(MessagesHistoryMessageAttachment messagesHistoryMessageAttachment, int i, int i2, Integer num, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesHistoryMessageAttachment, i, i2, (i3 & 8) != 0 ? null : num);
    }

    public final MessagesHistoryMessageAttachment getAttachment() {
        return this.attachment;
    }

    public final int getMessageId() {
        return this.messageId;
    }

    public final int getFromId() {
        return this.fromId;
    }

    public final Integer getForwardLevel() {
        return this.forwardLevel;
    }
}
