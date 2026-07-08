package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesConversation.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000f\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\bD\n\u0002\u0010\u000e\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001:\u0001hB\u0095\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\u0006\u0010\u0007\u001a\u00020\u0005\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0015\u0012\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u0017\u0012\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\"\u0012\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010%J\t\u0010J\u001a\u00020\u0003HÆ\u0003J\u0010\u0010K\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\u0010\u0010L\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\u000b\u0010M\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010N\u001a\u0004\u0018\u00010\u0015HÆ\u0003J\u0011\u0010O\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u0017HÆ\u0003J\u0011\u0010P\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u0017HÆ\u0003J\u000b\u0010Q\u001a\u0004\u0018\u00010\u001aHÆ\u0003J\u000b\u0010R\u001a\u0004\u0018\u00010\u001cHÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\u001eHÆ\u0003J\u0010\u0010T\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\t\u0010U\u001a\u00020\u0005HÆ\u0003J\u0010\u0010V\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\u000b\u0010W\u001a\u0004\u0018\u00010\"HÆ\u0003J\u0010\u0010X\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u00106J\u0010\u0010Y\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\t\u0010Z\u001a\u00020\u0005HÆ\u0003J\t\u0010[\u001a\u00020\u0005HÆ\u0003J\u000b\u0010\\\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0010\u0010]\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u00106J\u0010\u0010^\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u00106J\u0010\u0010_\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u0010'J\u000b\u0010`\u001a\u0004\u0018\u00010\u000fHÆ\u0003J¦\u0002\u0010a\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\b\b\u0002\u0010\u0007\u001a\u00020\u00052\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u00172\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u00172\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\"2\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\rHÆ\u0001¢\u0006\u0002\u0010bJ\u0013\u0010c\u001a\u00020\r2\b\u0010d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010e\u001a\u00020\u0005HÖ\u0001J\t\u0010f\u001a\u00020gHÖ\u0001R\u001a\u0010 \u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b&\u0010'R\u001a\u0010\u001f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b)\u0010'R\u0018\u0010\u001d\u001a\u0004\u0018\u00010\u001e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010+R\u0018\u0010!\u001a\u0004\u0018\u00010\"8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u001a8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u001e\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u00101R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b2\u0010'R\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u001a\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b\f\u0010'R\u001a\u0010$\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b$\u0010'R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00107\u001a\u0004\b5\u00106R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b8\u00104R\u001e\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b9\u00101R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b:\u0010;R\u0016\u0010\u0007\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u00104R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u000f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010>R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010@R\u0018\u0010\u001b\u001a\u0004\u0018\u00010\u001c8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010BR\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u001a\u0010#\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00107\u001a\u0004\bE\u00106R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bF\u0010GR\u001a\u0010\u0011\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\bH\u0010'R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00107\u001a\u0004\bI\u00106¨\u0006i"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesConversation;", "", "peer", "Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;", "lastMessageId", "", "inRead", "outRead", "sortId", "Lcom/vk/sdk/api/messages/dto/MessagesConversationSortId;", "lastConversationMessageId", "unreadCount", "isMarkedUnread", "", "outReadBy", "Lcom/vk/sdk/api/messages/dto/MessagesOutReadBy;", "important", "unanswered", "specialServiceType", "Lcom/vk/sdk/api/messages/dto/MessagesConversation$SpecialServiceType;", "messageRequestData", "Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;", "mentions", "", "expireMessages", "currentKeyboard", "Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "pushSettings", "Lcom/vk/sdk/api/messages/dto/MessagesPushSettings;", "canWrite", "Lcom/vk/sdk/api/messages/dto/MessagesConversationCanWrite;", "canSendMoney", "canReceiveMoney", "chatSettings", "Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;", "spamExpiration", "isNew", "(Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;IIILcom/vk/sdk/api/messages/dto/MessagesConversationSortId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesOutReadBy;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesConversation$SpecialServiceType;Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;Ljava/util/List;Ljava/util/List;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;Lcom/vk/sdk/api/messages/dto/MessagesPushSettings;Lcom/vk/sdk/api/messages/dto/MessagesConversationCanWrite;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;Ljava/lang/Integer;Ljava/lang/Boolean;)V", "getCanReceiveMoney", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getCanSendMoney", "getCanWrite", "()Lcom/vk/sdk/api/messages/dto/MessagesConversationCanWrite;", "getChatSettings", "()Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;", "getCurrentKeyboard", "()Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "getExpireMessages", "()Ljava/util/List;", "getImportant", "getInRead", "()I", "getLastConversationMessageId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getLastMessageId", "getMentions", "getMessageRequestData", "()Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;", "getOutRead", "getOutReadBy", "()Lcom/vk/sdk/api/messages/dto/MessagesOutReadBy;", "getPeer", "()Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;", "getPushSettings", "()Lcom/vk/sdk/api/messages/dto/MessagesPushSettings;", "getSortId", "()Lcom/vk/sdk/api/messages/dto/MessagesConversationSortId;", "getSpamExpiration", "getSpecialServiceType", "()Lcom/vk/sdk/api/messages/dto/MessagesConversation$SpecialServiceType;", "getUnanswered", "getUnreadCount", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;IIILcom/vk/sdk/api/messages/dto/MessagesConversationSortId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesOutReadBy;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesConversation$SpecialServiceType;Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;Ljava/util/List;Ljava/util/List;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;Lcom/vk/sdk/api/messages/dto/MessagesPushSettings;Lcom/vk/sdk/api/messages/dto/MessagesConversationCanWrite;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesConversation;", "equals", "other", "hashCode", "toString", "", "SpecialServiceType", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesConversation {

    @SerializedName("can_receive_money")
    private final Boolean canReceiveMoney;

    @SerializedName("can_send_money")
    private final Boolean canSendMoney;

    @SerializedName("can_write")
    private final MessagesConversationCanWrite canWrite;

    @SerializedName("chat_settings")
    private final MessagesChatSettings chatSettings;

    @SerializedName("current_keyboard")
    private final MessagesKeyboard currentKeyboard;

    @SerializedName("expire_messages")
    private final List<Integer> expireMessages;

    @SerializedName("important")
    private final Boolean important;

    @SerializedName("in_read")
    private final int inRead;

    @SerializedName("is_marked_unread")
    private final Boolean isMarkedUnread;

    @SerializedName("is_new")
    private final Boolean isNew;

    @SerializedName("last_conversation_message_id")
    private final Integer lastConversationMessageId;

    @SerializedName("last_message_id")
    private final int lastMessageId;

    @SerializedName("mentions")
    private final List<Integer> mentions;

    @SerializedName("message_request_data")
    private final MessagesMessageRequestData messageRequestData;

    @SerializedName("out_read")
    private final int outRead;

    @SerializedName("out_read_by")
    private final MessagesOutReadBy outReadBy;

    @SerializedName("peer")
    private final MessagesConversationPeer peer;

    @SerializedName("push_settings")
    private final MessagesPushSettings pushSettings;

    @SerializedName("sort_id")
    private final MessagesConversationSortId sortId;

    @SerializedName("spam_expiration")
    private final Integer spamExpiration;

    @SerializedName("special_service_type")
    private final SpecialServiceType specialServiceType;

    @SerializedName("unanswered")
    private final Boolean unanswered;

    @SerializedName("unread_count")
    private final Integer unreadCount;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesConversationPeer getPeer() {
        return this.peer;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Boolean getImportant() {
        return this.important;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Boolean getUnanswered() {
        return this.unanswered;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final SpecialServiceType getSpecialServiceType() {
        return this.specialServiceType;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final MessagesMessageRequestData getMessageRequestData() {
        return this.messageRequestData;
    }

    public final List<Integer> component14() {
        return this.mentions;
    }

    public final List<Integer> component15() {
        return this.expireMessages;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final MessagesKeyboard getCurrentKeyboard() {
        return this.currentKeyboard;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final MessagesPushSettings getPushSettings() {
        return this.pushSettings;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final MessagesConversationCanWrite getCanWrite() {
        return this.canWrite;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final Boolean getCanSendMoney() {
        return this.canSendMoney;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getLastMessageId() {
        return this.lastMessageId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Boolean getCanReceiveMoney() {
        return this.canReceiveMoney;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final MessagesChatSettings getChatSettings() {
        return this.chatSettings;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final Integer getSpamExpiration() {
        return this.spamExpiration;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final Boolean getIsNew() {
        return this.isNew;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getInRead() {
        return this.inRead;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getOutRead() {
        return this.outRead;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final MessagesConversationSortId getSortId() {
        return this.sortId;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getLastConversationMessageId() {
        return this.lastConversationMessageId;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getUnreadCount() {
        return this.unreadCount;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Boolean getIsMarkedUnread() {
        return this.isMarkedUnread;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final MessagesOutReadBy getOutReadBy() {
        return this.outReadBy;
    }

    public final MessagesConversation copy(MessagesConversationPeer peer, int lastMessageId, int inRead, int outRead, MessagesConversationSortId sortId, Integer lastConversationMessageId, Integer unreadCount, Boolean isMarkedUnread, MessagesOutReadBy outReadBy, Boolean important, Boolean unanswered, SpecialServiceType specialServiceType, MessagesMessageRequestData messageRequestData, List<Integer> mentions, List<Integer> expireMessages, MessagesKeyboard currentKeyboard, MessagesPushSettings pushSettings, MessagesConversationCanWrite canWrite, Boolean canSendMoney, Boolean canReceiveMoney, MessagesChatSettings chatSettings, Integer spamExpiration, Boolean isNew) {
        Intrinsics.checkNotNullParameter(peer, "peer");
        return new MessagesConversation(peer, lastMessageId, inRead, outRead, sortId, lastConversationMessageId, unreadCount, isMarkedUnread, outReadBy, important, unanswered, specialServiceType, messageRequestData, mentions, expireMessages, currentKeyboard, pushSettings, canWrite, canSendMoney, canReceiveMoney, chatSettings, spamExpiration, isNew);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesConversation)) {
            return false;
        }
        MessagesConversation messagesConversation = (MessagesConversation) other;
        return Intrinsics.areEqual(this.peer, messagesConversation.peer) && this.lastMessageId == messagesConversation.lastMessageId && this.inRead == messagesConversation.inRead && this.outRead == messagesConversation.outRead && Intrinsics.areEqual(this.sortId, messagesConversation.sortId) && Intrinsics.areEqual(this.lastConversationMessageId, messagesConversation.lastConversationMessageId) && Intrinsics.areEqual(this.unreadCount, messagesConversation.unreadCount) && Intrinsics.areEqual(this.isMarkedUnread, messagesConversation.isMarkedUnread) && Intrinsics.areEqual(this.outReadBy, messagesConversation.outReadBy) && Intrinsics.areEqual(this.important, messagesConversation.important) && Intrinsics.areEqual(this.unanswered, messagesConversation.unanswered) && this.specialServiceType == messagesConversation.specialServiceType && Intrinsics.areEqual(this.messageRequestData, messagesConversation.messageRequestData) && Intrinsics.areEqual(this.mentions, messagesConversation.mentions) && Intrinsics.areEqual(this.expireMessages, messagesConversation.expireMessages) && Intrinsics.areEqual(this.currentKeyboard, messagesConversation.currentKeyboard) && Intrinsics.areEqual(this.pushSettings, messagesConversation.pushSettings) && Intrinsics.areEqual(this.canWrite, messagesConversation.canWrite) && Intrinsics.areEqual(this.canSendMoney, messagesConversation.canSendMoney) && Intrinsics.areEqual(this.canReceiveMoney, messagesConversation.canReceiveMoney) && Intrinsics.areEqual(this.chatSettings, messagesConversation.chatSettings) && Intrinsics.areEqual(this.spamExpiration, messagesConversation.spamExpiration) && Intrinsics.areEqual(this.isNew, messagesConversation.isNew);
    }

    public int hashCode() {
        int iHashCode = ((((((this.peer.hashCode() * 31) + this.lastMessageId) * 31) + this.inRead) * 31) + this.outRead) * 31;
        MessagesConversationSortId messagesConversationSortId = this.sortId;
        int iHashCode2 = (iHashCode + (messagesConversationSortId == null ? 0 : messagesConversationSortId.hashCode())) * 31;
        Integer num = this.lastConversationMessageId;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.unreadCount;
        int iHashCode4 = (iHashCode3 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Boolean bool = this.isMarkedUnread;
        int iHashCode5 = (iHashCode4 + (bool == null ? 0 : bool.hashCode())) * 31;
        MessagesOutReadBy messagesOutReadBy = this.outReadBy;
        int iHashCode6 = (iHashCode5 + (messagesOutReadBy == null ? 0 : messagesOutReadBy.hashCode())) * 31;
        Boolean bool2 = this.important;
        int iHashCode7 = (iHashCode6 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.unanswered;
        int iHashCode8 = (iHashCode7 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        SpecialServiceType specialServiceType = this.specialServiceType;
        int iHashCode9 = (iHashCode8 + (specialServiceType == null ? 0 : specialServiceType.hashCode())) * 31;
        MessagesMessageRequestData messagesMessageRequestData = this.messageRequestData;
        int iHashCode10 = (iHashCode9 + (messagesMessageRequestData == null ? 0 : messagesMessageRequestData.hashCode())) * 31;
        List<Integer> list = this.mentions;
        int iHashCode11 = (iHashCode10 + (list == null ? 0 : list.hashCode())) * 31;
        List<Integer> list2 = this.expireMessages;
        int iHashCode12 = (iHashCode11 + (list2 == null ? 0 : list2.hashCode())) * 31;
        MessagesKeyboard messagesKeyboard = this.currentKeyboard;
        int iHashCode13 = (iHashCode12 + (messagesKeyboard == null ? 0 : messagesKeyboard.hashCode())) * 31;
        MessagesPushSettings messagesPushSettings = this.pushSettings;
        int iHashCode14 = (iHashCode13 + (messagesPushSettings == null ? 0 : messagesPushSettings.hashCode())) * 31;
        MessagesConversationCanWrite messagesConversationCanWrite = this.canWrite;
        int iHashCode15 = (iHashCode14 + (messagesConversationCanWrite == null ? 0 : messagesConversationCanWrite.hashCode())) * 31;
        Boolean bool4 = this.canSendMoney;
        int iHashCode16 = (iHashCode15 + (bool4 == null ? 0 : bool4.hashCode())) * 31;
        Boolean bool5 = this.canReceiveMoney;
        int iHashCode17 = (iHashCode16 + (bool5 == null ? 0 : bool5.hashCode())) * 31;
        MessagesChatSettings messagesChatSettings = this.chatSettings;
        int iHashCode18 = (iHashCode17 + (messagesChatSettings == null ? 0 : messagesChatSettings.hashCode())) * 31;
        Integer num3 = this.spamExpiration;
        int iHashCode19 = (iHashCode18 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Boolean bool6 = this.isNew;
        return iHashCode19 + (bool6 != null ? bool6.hashCode() : 0);
    }

    public String toString() {
        return "MessagesConversation(peer=" + this.peer + ", lastMessageId=" + this.lastMessageId + ", inRead=" + this.inRead + ", outRead=" + this.outRead + ", sortId=" + this.sortId + ", lastConversationMessageId=" + this.lastConversationMessageId + ", unreadCount=" + this.unreadCount + ", isMarkedUnread=" + this.isMarkedUnread + ", outReadBy=" + this.outReadBy + ", important=" + this.important + ", unanswered=" + this.unanswered + ", specialServiceType=" + this.specialServiceType + ", messageRequestData=" + this.messageRequestData + ", mentions=" + this.mentions + ", expireMessages=" + this.expireMessages + ", currentKeyboard=" + this.currentKeyboard + ", pushSettings=" + this.pushSettings + ", canWrite=" + this.canWrite + ", canSendMoney=" + this.canSendMoney + ", canReceiveMoney=" + this.canReceiveMoney + ", chatSettings=" + this.chatSettings + ", spamExpiration=" + this.spamExpiration + ", isNew=" + this.isNew + ')';
    }

    public MessagesConversation(MessagesConversationPeer peer, int i, int i2, int i3, MessagesConversationSortId messagesConversationSortId, Integer num, Integer num2, Boolean bool, MessagesOutReadBy messagesOutReadBy, Boolean bool2, Boolean bool3, SpecialServiceType specialServiceType, MessagesMessageRequestData messagesMessageRequestData, List<Integer> list, List<Integer> list2, MessagesKeyboard messagesKeyboard, MessagesPushSettings messagesPushSettings, MessagesConversationCanWrite messagesConversationCanWrite, Boolean bool4, Boolean bool5, MessagesChatSettings messagesChatSettings, Integer num3, Boolean bool6) {
        Intrinsics.checkNotNullParameter(peer, "peer");
        this.peer = peer;
        this.lastMessageId = i;
        this.inRead = i2;
        this.outRead = i3;
        this.sortId = messagesConversationSortId;
        this.lastConversationMessageId = num;
        this.unreadCount = num2;
        this.isMarkedUnread = bool;
        this.outReadBy = messagesOutReadBy;
        this.important = bool2;
        this.unanswered = bool3;
        this.specialServiceType = specialServiceType;
        this.messageRequestData = messagesMessageRequestData;
        this.mentions = list;
        this.expireMessages = list2;
        this.currentKeyboard = messagesKeyboard;
        this.pushSettings = messagesPushSettings;
        this.canWrite = messagesConversationCanWrite;
        this.canSendMoney = bool4;
        this.canReceiveMoney = bool5;
        this.chatSettings = messagesChatSettings;
        this.spamExpiration = num3;
        this.isNew = bool6;
    }

    public /* synthetic */ MessagesConversation(MessagesConversationPeer messagesConversationPeer, int i, int i2, int i3, MessagesConversationSortId messagesConversationSortId, Integer num, Integer num2, Boolean bool, MessagesOutReadBy messagesOutReadBy, Boolean bool2, Boolean bool3, SpecialServiceType specialServiceType, MessagesMessageRequestData messagesMessageRequestData, List list, List list2, MessagesKeyboard messagesKeyboard, MessagesPushSettings messagesPushSettings, MessagesConversationCanWrite messagesConversationCanWrite, Boolean bool4, Boolean bool5, MessagesChatSettings messagesChatSettings, Integer num3, Boolean bool6, int i4, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesConversationPeer, i, i2, i3, (i4 & 16) != 0 ? null : messagesConversationSortId, (i4 & 32) != 0 ? null : num, (i4 & 64) != 0 ? null : num2, (i4 & 128) != 0 ? null : bool, (i4 & 256) != 0 ? null : messagesOutReadBy, (i4 & 512) != 0 ? null : bool2, (i4 & 1024) != 0 ? null : bool3, (i4 & 2048) != 0 ? null : specialServiceType, (i4 & 4096) != 0 ? null : messagesMessageRequestData, (i4 & 8192) != 0 ? null : list, (i4 & 16384) != 0 ? null : list2, (32768 & i4) != 0 ? null : messagesKeyboard, (65536 & i4) != 0 ? null : messagesPushSettings, (131072 & i4) != 0 ? null : messagesConversationCanWrite, (262144 & i4) != 0 ? null : bool4, (524288 & i4) != 0 ? null : bool5, (1048576 & i4) != 0 ? null : messagesChatSettings, (2097152 & i4) != 0 ? null : num3, (i4 & 4194304) != 0 ? null : bool6);
    }

    public final MessagesConversationPeer getPeer() {
        return this.peer;
    }

    public final int getLastMessageId() {
        return this.lastMessageId;
    }

    public final int getInRead() {
        return this.inRead;
    }

    public final int getOutRead() {
        return this.outRead;
    }

    public final MessagesConversationSortId getSortId() {
        return this.sortId;
    }

    public final Integer getLastConversationMessageId() {
        return this.lastConversationMessageId;
    }

    public final Integer getUnreadCount() {
        return this.unreadCount;
    }

    public final Boolean isMarkedUnread() {
        return this.isMarkedUnread;
    }

    public final MessagesOutReadBy getOutReadBy() {
        return this.outReadBy;
    }

    public final Boolean getImportant() {
        return this.important;
    }

    public final Boolean getUnanswered() {
        return this.unanswered;
    }

    public final SpecialServiceType getSpecialServiceType() {
        return this.specialServiceType;
    }

    public final MessagesMessageRequestData getMessageRequestData() {
        return this.messageRequestData;
    }

    public final List<Integer> getMentions() {
        return this.mentions;
    }

    public final List<Integer> getExpireMessages() {
        return this.expireMessages;
    }

    public final MessagesKeyboard getCurrentKeyboard() {
        return this.currentKeyboard;
    }

    public final MessagesPushSettings getPushSettings() {
        return this.pushSettings;
    }

    public final MessagesConversationCanWrite getCanWrite() {
        return this.canWrite;
    }

    public final Boolean getCanSendMoney() {
        return this.canSendMoney;
    }

    public final Boolean getCanReceiveMoney() {
        return this.canReceiveMoney;
    }

    public final MessagesChatSettings getChatSettings() {
        return this.chatSettings;
    }

    public final Integer getSpamExpiration() {
        return this.spamExpiration;
    }

    public final Boolean isNew() {
        return this.isNew;
    }

    /* JADX INFO: compiled from: MessagesConversation.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0005\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007¨\u0006\b"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesConversation$SpecialServiceType;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "BUSINESS_NOTIFY", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum SpecialServiceType {
        BUSINESS_NOTIFY("business_notify");

        private final String value;

        SpecialServiceType(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
