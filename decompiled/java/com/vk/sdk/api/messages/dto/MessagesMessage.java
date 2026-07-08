package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseGeo;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesMessage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000L\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\bK\b\u0086\b\u0018\u00002\u00020\u0001B·\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u000e\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u0016¢\u0006\u0002\u0010&J\t\u0010K\u001a\u00020\u0003HÆ\u0003J\u0010\u0010L\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u000b\u0010M\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010N\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u000b\u0010O\u001a\u0004\u0018\u00010\u0014HÆ\u0003J\u0010\u0010P\u001a\u0004\u0018\u00010\u0016HÆ\u0003¢\u0006\u0002\u00109J\u0010\u0010Q\u001a\u0004\u0018\u00010\u0016HÆ\u0003¢\u0006\u0002\u00109J\u0010\u0010R\u001a\u0004\u0018\u00010\u0016HÆ\u0003¢\u0006\u0002\u00109J\u000b\u0010S\u001a\u0004\u0018\u00010\u001aHÆ\u0003J\u0010\u0010T\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u000b\u0010U\u001a\u0004\u0018\u00010\nHÆ\u0003J\t\u0010V\u001a\u00020\u0003HÆ\u0003J\u0010\u0010W\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u000b\u0010X\u001a\u0004\u0018\u00010\nHÆ\u0003J\u000b\u0010Y\u001a\u0004\u0018\u00010\nHÆ\u0003J\u000b\u0010Z\u001a\u0004\u0018\u00010!HÆ\u0003J\u0010\u0010[\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u0010\u0010\\\u001a\u0004\u0018\u00010\u0016HÆ\u0003¢\u0006\u0002\u00109J\u0010\u0010]\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u0010\u0010^\u001a\u0004\u0018\u00010\u0016HÆ\u0003¢\u0006\u0002\u00109J\t\u0010_\u001a\u00020\u0003HÆ\u0003J\t\u0010`\u001a\u00020\u0007HÆ\u0003J\t\u0010a\u001a\u00020\u0003HÆ\u0003J\t\u0010b\u001a\u00020\nHÆ\u0003J\u000b\u0010c\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u0010\u0010d\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010*J\u0011\u0010e\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u000eHÆ\u0003JÌ\u0002\u0010f\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u000e2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u0016HÆ\u0001¢\u0006\u0002\u0010gJ\u0013\u0010h\u001a\u00020\u00162\b\u0010i\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010j\u001a\u00020\u0003HÖ\u0001J\t\u0010k\u001a\u00020\nHÖ\u0001R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\b)\u0010*R\u001e\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\b.\u0010*R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u00100R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u00102R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00100R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u0010(R\u0018\u0010\u0013\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u00106R\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00100R\u001a\u0010\u0015\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b8\u00109R\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b\u0018\u00109R\u001a\u0010\u0017\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b\u0017\u00109R\u001a\u0010%\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b%\u00109R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u001a8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u0010<R\u001a\u0010\u001b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\b=\u0010*R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b>\u00102R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010@R\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u00100R\u001a\u0010$\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\bB\u0010*R\u001a\u0010\u001d\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\bC\u0010*R\u0018\u0010\u001e\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bD\u0010@R\u0018\u0010\u001f\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010@R\u0018\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bF\u0010GR\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bH\u0010@R\u001a\u0010\"\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010+\u001a\u0004\bI\u0010*R\u001a\u0010#\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\bJ\u00109¨\u0006l"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesMessage;", "", "date", "", "fromId", "id", "out", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "peerId", "text", "", "action", "adminAuthorId", "attachments", "", "Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachment;", "conversationMessageId", "deleted", "fwdMessages", "geo", "Lcom/vk/sdk/api/base/dto/BaseGeo;", "important", "", "isHidden", "isCropped", "keyboard", "Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "membersCount", "payload", "randomId", "ref", "refSource", "replyMessage", "Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;", "updateTime", "wasListened", "pinnedAt", "isSilent", "(IIILcom/vk/sdk/api/base/dto/BaseBoolInt;ILjava/lang/String;Ljava/lang/Object;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Object;Lcom/vk/sdk/api/base/dto/BaseGeo;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;)V", "getAction", "()Ljava/lang/Object;", "getAdminAuthorId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAttachments", "()Ljava/util/List;", "getConversationMessageId", "getDate", "()I", "getDeleted", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getFromId", "getFwdMessages", "getGeo", "()Lcom/vk/sdk/api/base/dto/BaseGeo;", "getId", "getImportant", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getKeyboard", "()Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "getMembersCount", "getOut", "getPayload", "()Ljava/lang/String;", "getPeerId", "getPinnedAt", "getRandomId", "getRef", "getRefSource", "getReplyMessage", "()Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;", "getText", "getUpdateTime", "getWasListened", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IIILcom/vk/sdk/api/base/dto/BaseBoolInt;ILjava/lang/String;Ljava/lang/Object;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Object;Lcom/vk/sdk/api/base/dto/BaseGeo;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesForeignMessage;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesMessage;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesMessage {

    @SerializedName("action")
    private final Object action;

    @SerializedName("admin_author_id")
    private final Integer adminAuthorId;

    @SerializedName("attachments")
    private final List<MessagesMessageAttachment> attachments;

    @SerializedName("conversation_message_id")
    private final Integer conversationMessageId;

    @SerializedName("date")
    private final int date;

    @SerializedName("deleted")
    private final BaseBoolInt deleted;

    @SerializedName("from_id")
    private final int fromId;

    @SerializedName("fwd_messages")
    private final Object fwdMessages;

    @SerializedName("geo")
    private final BaseGeo geo;

    @SerializedName("id")
    private final int id;

    @SerializedName("important")
    private final Boolean important;

    @SerializedName("is_cropped")
    private final Boolean isCropped;

    @SerializedName("is_hidden")
    private final Boolean isHidden;

    @SerializedName("is_silent")
    private final Boolean isSilent;

    @SerializedName("keyboard")
    private final MessagesKeyboard keyboard;

    @SerializedName("members_count")
    private final Integer membersCount;

    @SerializedName("out")
    private final BaseBoolInt out;

    @SerializedName("payload")
    private final String payload;

    @SerializedName("peer_id")
    private final int peerId;

    @SerializedName("pinned_at")
    private final Integer pinnedAt;

    @SerializedName("random_id")
    private final Integer randomId;

    @SerializedName("ref")
    private final String ref;

    @SerializedName("ref_source")
    private final String refSource;

    @SerializedName("reply_message")
    private final MessagesForeignMessage replyMessage;

    @SerializedName("text")
    private final String text;

    @SerializedName("update_time")
    private final Integer updateTime;

    @SerializedName("was_listened")
    private final Boolean wasListened;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getConversationMessageId() {
        return this.conversationMessageId;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final BaseBoolInt getDeleted() {
        return this.deleted;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Object getFwdMessages() {
        return this.fwdMessages;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final BaseGeo getGeo() {
        return this.geo;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Boolean getImportant() {
        return this.important;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Boolean getIsHidden() {
        return this.isHidden;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Boolean getIsCropped() {
        return this.isCropped;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final MessagesKeyboard getKeyboard() {
        return this.keyboard;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getMembersCount() {
        return this.membersCount;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final String getPayload() {
        return this.payload;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getFromId() {
        return this.fromId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Integer getRandomId() {
        return this.randomId;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final String getRef() {
        return this.ref;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final String getRefSource() {
        return this.refSource;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final MessagesForeignMessage getReplyMessage() {
        return this.replyMessage;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final Integer getUpdateTime() {
        return this.updateTime;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final Boolean getWasListened() {
        return this.wasListened;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final Integer getPinnedAt() {
        return this.pinnedAt;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final Boolean getIsSilent() {
        return this.isSilent;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseBoolInt getOut() {
        return this.out;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getPeerId() {
        return this.peerId;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getText() {
        return this.text;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Object getAction() {
        return this.action;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getAdminAuthorId() {
        return this.adminAuthorId;
    }

    public final List<MessagesMessageAttachment> component9() {
        return this.attachments;
    }

    public final MessagesMessage copy(int date, int fromId, int id, BaseBoolInt out, int peerId, String text, Object action, Integer adminAuthorId, List<MessagesMessageAttachment> attachments, Integer conversationMessageId, BaseBoolInt deleted, Object fwdMessages, BaseGeo geo, Boolean important, Boolean isHidden, Boolean isCropped, MessagesKeyboard keyboard, Integer membersCount, String payload, Integer randomId, String ref, String refSource, MessagesForeignMessage replyMessage, Integer updateTime, Boolean wasListened, Integer pinnedAt, Boolean isSilent) {
        Intrinsics.checkNotNullParameter(out, "out");
        Intrinsics.checkNotNullParameter(text, "text");
        return new MessagesMessage(date, fromId, id, out, peerId, text, action, adminAuthorId, attachments, conversationMessageId, deleted, fwdMessages, geo, important, isHidden, isCropped, keyboard, membersCount, payload, randomId, ref, refSource, replyMessage, updateTime, wasListened, pinnedAt, isSilent);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesMessage)) {
            return false;
        }
        MessagesMessage messagesMessage = (MessagesMessage) other;
        return this.date == messagesMessage.date && this.fromId == messagesMessage.fromId && this.id == messagesMessage.id && this.out == messagesMessage.out && this.peerId == messagesMessage.peerId && Intrinsics.areEqual(this.text, messagesMessage.text) && Intrinsics.areEqual(this.action, messagesMessage.action) && Intrinsics.areEqual(this.adminAuthorId, messagesMessage.adminAuthorId) && Intrinsics.areEqual(this.attachments, messagesMessage.attachments) && Intrinsics.areEqual(this.conversationMessageId, messagesMessage.conversationMessageId) && this.deleted == messagesMessage.deleted && Intrinsics.areEqual(this.fwdMessages, messagesMessage.fwdMessages) && Intrinsics.areEqual(this.geo, messagesMessage.geo) && Intrinsics.areEqual(this.important, messagesMessage.important) && Intrinsics.areEqual(this.isHidden, messagesMessage.isHidden) && Intrinsics.areEqual(this.isCropped, messagesMessage.isCropped) && Intrinsics.areEqual(this.keyboard, messagesMessage.keyboard) && Intrinsics.areEqual(this.membersCount, messagesMessage.membersCount) && Intrinsics.areEqual(this.payload, messagesMessage.payload) && Intrinsics.areEqual(this.randomId, messagesMessage.randomId) && Intrinsics.areEqual(this.ref, messagesMessage.ref) && Intrinsics.areEqual(this.refSource, messagesMessage.refSource) && Intrinsics.areEqual(this.replyMessage, messagesMessage.replyMessage) && Intrinsics.areEqual(this.updateTime, messagesMessage.updateTime) && Intrinsics.areEqual(this.wasListened, messagesMessage.wasListened) && Intrinsics.areEqual(this.pinnedAt, messagesMessage.pinnedAt) && Intrinsics.areEqual(this.isSilent, messagesMessage.isSilent);
    }

    public int hashCode() {
        int iHashCode = ((((((((((this.date * 31) + this.fromId) * 31) + this.id) * 31) + this.out.hashCode()) * 31) + this.peerId) * 31) + this.text.hashCode()) * 31;
        Object obj = this.action;
        int iHashCode2 = (iHashCode + (obj == null ? 0 : obj.hashCode())) * 31;
        Integer num = this.adminAuthorId;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        List<MessagesMessageAttachment> list = this.attachments;
        int iHashCode4 = (iHashCode3 + (list == null ? 0 : list.hashCode())) * 31;
        Integer num2 = this.conversationMessageId;
        int iHashCode5 = (iHashCode4 + (num2 == null ? 0 : num2.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.deleted;
        int iHashCode6 = (iHashCode5 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        Object obj2 = this.fwdMessages;
        int iHashCode7 = (iHashCode6 + (obj2 == null ? 0 : obj2.hashCode())) * 31;
        BaseGeo baseGeo = this.geo;
        int iHashCode8 = (iHashCode7 + (baseGeo == null ? 0 : baseGeo.hashCode())) * 31;
        Boolean bool = this.important;
        int iHashCode9 = (iHashCode8 + (bool == null ? 0 : bool.hashCode())) * 31;
        Boolean bool2 = this.isHidden;
        int iHashCode10 = (iHashCode9 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.isCropped;
        int iHashCode11 = (iHashCode10 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        MessagesKeyboard messagesKeyboard = this.keyboard;
        int iHashCode12 = (iHashCode11 + (messagesKeyboard == null ? 0 : messagesKeyboard.hashCode())) * 31;
        Integer num3 = this.membersCount;
        int iHashCode13 = (iHashCode12 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str = this.payload;
        int iHashCode14 = (iHashCode13 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num4 = this.randomId;
        int iHashCode15 = (iHashCode14 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str2 = this.ref;
        int iHashCode16 = (iHashCode15 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.refSource;
        int iHashCode17 = (iHashCode16 + (str3 == null ? 0 : str3.hashCode())) * 31;
        MessagesForeignMessage messagesForeignMessage = this.replyMessage;
        int iHashCode18 = (iHashCode17 + (messagesForeignMessage == null ? 0 : messagesForeignMessage.hashCode())) * 31;
        Integer num5 = this.updateTime;
        int iHashCode19 = (iHashCode18 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Boolean bool4 = this.wasListened;
        int iHashCode20 = (iHashCode19 + (bool4 == null ? 0 : bool4.hashCode())) * 31;
        Integer num6 = this.pinnedAt;
        int iHashCode21 = (iHashCode20 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Boolean bool5 = this.isSilent;
        return iHashCode21 + (bool5 != null ? bool5.hashCode() : 0);
    }

    public String toString() {
        return "MessagesMessage(date=" + this.date + ", fromId=" + this.fromId + ", id=" + this.id + ", out=" + this.out + ", peerId=" + this.peerId + ", text=" + this.text + ", action=" + this.action + ", adminAuthorId=" + this.adminAuthorId + ", attachments=" + this.attachments + ", conversationMessageId=" + this.conversationMessageId + ", deleted=" + this.deleted + ", fwdMessages=" + this.fwdMessages + ", geo=" + this.geo + ", important=" + this.important + ", isHidden=" + this.isHidden + ", isCropped=" + this.isCropped + ", keyboard=" + this.keyboard + ", membersCount=" + this.membersCount + ", payload=" + this.payload + ", randomId=" + this.randomId + ", ref=" + this.ref + ", refSource=" + this.refSource + ", replyMessage=" + this.replyMessage + ", updateTime=" + this.updateTime + ", wasListened=" + this.wasListened + ", pinnedAt=" + this.pinnedAt + ", isSilent=" + this.isSilent + ')';
    }

    public MessagesMessage(int i, int i2, int i3, BaseBoolInt out, int i4, String text, Object obj, Integer num, List<MessagesMessageAttachment> list, Integer num2, BaseBoolInt baseBoolInt, Object obj2, BaseGeo baseGeo, Boolean bool, Boolean bool2, Boolean bool3, MessagesKeyboard messagesKeyboard, Integer num3, String str, Integer num4, String str2, String str3, MessagesForeignMessage messagesForeignMessage, Integer num5, Boolean bool4, Integer num6, Boolean bool5) {
        Intrinsics.checkNotNullParameter(out, "out");
        Intrinsics.checkNotNullParameter(text, "text");
        this.date = i;
        this.fromId = i2;
        this.id = i3;
        this.out = out;
        this.peerId = i4;
        this.text = text;
        this.action = obj;
        this.adminAuthorId = num;
        this.attachments = list;
        this.conversationMessageId = num2;
        this.deleted = baseBoolInt;
        this.fwdMessages = obj2;
        this.geo = baseGeo;
        this.important = bool;
        this.isHidden = bool2;
        this.isCropped = bool3;
        this.keyboard = messagesKeyboard;
        this.membersCount = num3;
        this.payload = str;
        this.randomId = num4;
        this.ref = str2;
        this.refSource = str3;
        this.replyMessage = messagesForeignMessage;
        this.updateTime = num5;
        this.wasListened = bool4;
        this.pinnedAt = num6;
        this.isSilent = bool5;
    }

    public /* synthetic */ MessagesMessage(int i, int i2, int i3, BaseBoolInt baseBoolInt, int i4, String str, Object obj, Integer num, List list, Integer num2, BaseBoolInt baseBoolInt2, Object obj2, BaseGeo baseGeo, Boolean bool, Boolean bool2, Boolean bool3, MessagesKeyboard messagesKeyboard, Integer num3, String str2, Integer num4, String str3, String str4, MessagesForeignMessage messagesForeignMessage, Integer num5, Boolean bool4, Integer num6, Boolean bool5, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, i3, baseBoolInt, i4, str, (i5 & 64) != 0 ? null : obj, (i5 & 128) != 0 ? null : num, (i5 & 256) != 0 ? null : list, (i5 & 512) != 0 ? null : num2, (i5 & 1024) != 0 ? null : baseBoolInt2, (i5 & 2048) != 0 ? null : obj2, (i5 & 4096) != 0 ? null : baseGeo, (i5 & 8192) != 0 ? null : bool, (i5 & 16384) != 0 ? null : bool2, (32768 & i5) != 0 ? null : bool3, (65536 & i5) != 0 ? null : messagesKeyboard, (131072 & i5) != 0 ? null : num3, (262144 & i5) != 0 ? null : str2, (524288 & i5) != 0 ? null : num4, (1048576 & i5) != 0 ? null : str3, (2097152 & i5) != 0 ? null : str4, (4194304 & i5) != 0 ? null : messagesForeignMessage, (8388608 & i5) != 0 ? null : num5, (16777216 & i5) != 0 ? null : bool4, (33554432 & i5) != 0 ? null : num6, (i5 & 67108864) != 0 ? null : bool5);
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

    public final BaseBoolInt getOut() {
        return this.out;
    }

    public final int getPeerId() {
        return this.peerId;
    }

    public final String getText() {
        return this.text;
    }

    public final Object getAction() {
        return this.action;
    }

    public final Integer getAdminAuthorId() {
        return this.adminAuthorId;
    }

    public final List<MessagesMessageAttachment> getAttachments() {
        return this.attachments;
    }

    public final Integer getConversationMessageId() {
        return this.conversationMessageId;
    }

    public final BaseBoolInt getDeleted() {
        return this.deleted;
    }

    public final Object getFwdMessages() {
        return this.fwdMessages;
    }

    public final BaseGeo getGeo() {
        return this.geo;
    }

    public final Boolean getImportant() {
        return this.important;
    }

    public final Boolean isHidden() {
        return this.isHidden;
    }

    public final Boolean isCropped() {
        return this.isCropped;
    }

    public final MessagesKeyboard getKeyboard() {
        return this.keyboard;
    }

    public final Integer getMembersCount() {
        return this.membersCount;
    }

    public final String getPayload() {
        return this.payload;
    }

    public final Integer getRandomId() {
        return this.randomId;
    }

    public final String getRef() {
        return this.ref;
    }

    public final String getRefSource() {
        return this.refSource;
    }

    public final MessagesForeignMessage getReplyMessage() {
        return this.replyMessage;
    }

    public final Integer getUpdateTime() {
        return this.updateTime;
    }

    public final Boolean getWasListened() {
        return this.wasListened;
    }

    public final Integer getPinnedAt() {
        return this.pinnedAt;
    }

    public final Boolean isSilent() {
        return this.isSilent;
    }
}
