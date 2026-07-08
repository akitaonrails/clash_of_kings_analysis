package com.vk.sdk.api.messages.dto;

import com.google.firebase.messaging.Constants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesDeleteChatPhotoResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u000b\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003J&\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\t\u0010\n¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesDeleteChatPhotoResponse;", "", "messageId", "", "chat", "Lcom/vk/sdk/api/messages/dto/MessagesChat;", "(Ljava/lang/Integer;Lcom/vk/sdk/api/messages/dto/MessagesChat;)V", "getChat", "()Lcom/vk/sdk/api/messages/dto/MessagesChat;", "getMessageId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "component1", "component2", "copy", "(Ljava/lang/Integer;Lcom/vk/sdk/api/messages/dto/MessagesChat;)Lcom/vk/sdk/api/messages/dto/MessagesDeleteChatPhotoResponse;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesDeleteChatPhotoResponse {

    @SerializedName("chat")
    private final MessagesChat chat;

    @SerializedName(Constants.MessagePayloadKeys.MSGID_SERVER)
    private final Integer messageId;

    /* JADX WARN: Multi-variable type inference failed */
    public MessagesDeleteChatPhotoResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ MessagesDeleteChatPhotoResponse copy$default(MessagesDeleteChatPhotoResponse messagesDeleteChatPhotoResponse, Integer num, MessagesChat messagesChat, int i, Object obj) {
        if ((i & 1) != 0) {
            num = messagesDeleteChatPhotoResponse.messageId;
        }
        if ((i & 2) != 0) {
            messagesChat = messagesDeleteChatPhotoResponse.chat;
        }
        return messagesDeleteChatPhotoResponse.copy(num, messagesChat);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getMessageId() {
        return this.messageId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final MessagesChat getChat() {
        return this.chat;
    }

    public final MessagesDeleteChatPhotoResponse copy(Integer messageId, MessagesChat chat) {
        return new MessagesDeleteChatPhotoResponse(messageId, chat);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesDeleteChatPhotoResponse)) {
            return false;
        }
        MessagesDeleteChatPhotoResponse messagesDeleteChatPhotoResponse = (MessagesDeleteChatPhotoResponse) other;
        return Intrinsics.areEqual(this.messageId, messagesDeleteChatPhotoResponse.messageId) && Intrinsics.areEqual(this.chat, messagesDeleteChatPhotoResponse.chat);
    }

    public int hashCode() {
        Integer num = this.messageId;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        MessagesChat messagesChat = this.chat;
        return iHashCode + (messagesChat != null ? messagesChat.hashCode() : 0);
    }

    public String toString() {
        return "MessagesDeleteChatPhotoResponse(messageId=" + this.messageId + ", chat=" + this.chat + ')';
    }

    public MessagesDeleteChatPhotoResponse(Integer num, MessagesChat messagesChat) {
        this.messageId = num;
        this.chat = messagesChat;
    }

    public /* synthetic */ MessagesDeleteChatPhotoResponse(Integer num, MessagesChat messagesChat, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : messagesChat);
    }

    public final Integer getMessageId() {
        return this.messageId;
    }

    public final MessagesChat getChat() {
        return this.chat;
    }
}
