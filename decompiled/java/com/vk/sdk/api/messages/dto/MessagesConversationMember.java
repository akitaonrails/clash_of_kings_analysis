package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesConversationMember.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u001e\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u001f\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001Ba\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\fJ\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u001b\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u001c\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u001d\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011Jl\u0010\u001f\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010 J\u0013\u0010!\u001a\u00020\u00052\b\u0010\"\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010#\u001a\u00020\u0003HÖ\u0001J\t\u0010$\u001a\u00020%HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\r\u0010\u000eR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0010\u0010\u0011R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\u0007\u0010\u000eR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\t\u0010\u000eR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\b\u0010\u000eR\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0013\u0010\u0011R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0016\u0010\u0011¨\u0006&"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesConversationMember;", "", "memberId", "", "canKick", "", "invitedBy", "isAdmin", "isOwner", "isMessageRequest", "joinDate", "requestDate", "(ILjava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCanKick", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getInvitedBy", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getJoinDate", "getMemberId", "()I", "getRequestDate", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "(ILjava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesConversationMember;", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesConversationMember {

    @SerializedName("can_kick")
    private final Boolean canKick;

    @SerializedName("invited_by")
    private final Integer invitedBy;

    @SerializedName("is_admin")
    private final Boolean isAdmin;

    @SerializedName("is_message_request")
    private final Boolean isMessageRequest;

    @SerializedName("is_owner")
    private final Boolean isOwner;

    @SerializedName("join_date")
    private final Integer joinDate;

    @SerializedName("member_id")
    private final int memberId;

    @SerializedName("request_date")
    private final Integer requestDate;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getMemberId() {
        return this.memberId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Boolean getCanKick() {
        return this.canKick;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getInvitedBy() {
        return this.invitedBy;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Boolean getIsAdmin() {
        return this.isAdmin;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Boolean getIsOwner() {
        return this.isOwner;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Boolean getIsMessageRequest() {
        return this.isMessageRequest;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getJoinDate() {
        return this.joinDate;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getRequestDate() {
        return this.requestDate;
    }

    public final MessagesConversationMember copy(int memberId, Boolean canKick, Integer invitedBy, Boolean isAdmin, Boolean isOwner, Boolean isMessageRequest, Integer joinDate, Integer requestDate) {
        return new MessagesConversationMember(memberId, canKick, invitedBy, isAdmin, isOwner, isMessageRequest, joinDate, requestDate);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesConversationMember)) {
            return false;
        }
        MessagesConversationMember messagesConversationMember = (MessagesConversationMember) other;
        return this.memberId == messagesConversationMember.memberId && Intrinsics.areEqual(this.canKick, messagesConversationMember.canKick) && Intrinsics.areEqual(this.invitedBy, messagesConversationMember.invitedBy) && Intrinsics.areEqual(this.isAdmin, messagesConversationMember.isAdmin) && Intrinsics.areEqual(this.isOwner, messagesConversationMember.isOwner) && Intrinsics.areEqual(this.isMessageRequest, messagesConversationMember.isMessageRequest) && Intrinsics.areEqual(this.joinDate, messagesConversationMember.joinDate) && Intrinsics.areEqual(this.requestDate, messagesConversationMember.requestDate);
    }

    public int hashCode() {
        int i = this.memberId * 31;
        Boolean bool = this.canKick;
        int iHashCode = (i + (bool == null ? 0 : bool.hashCode())) * 31;
        Integer num = this.invitedBy;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Boolean bool2 = this.isAdmin;
        int iHashCode3 = (iHashCode2 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.isOwner;
        int iHashCode4 = (iHashCode3 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        Boolean bool4 = this.isMessageRequest;
        int iHashCode5 = (iHashCode4 + (bool4 == null ? 0 : bool4.hashCode())) * 31;
        Integer num2 = this.joinDate;
        int iHashCode6 = (iHashCode5 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.requestDate;
        return iHashCode6 + (num3 != null ? num3.hashCode() : 0);
    }

    public String toString() {
        return "MessagesConversationMember(memberId=" + this.memberId + ", canKick=" + this.canKick + ", invitedBy=" + this.invitedBy + ", isAdmin=" + this.isAdmin + ", isOwner=" + this.isOwner + ", isMessageRequest=" + this.isMessageRequest + ", joinDate=" + this.joinDate + ", requestDate=" + this.requestDate + ')';
    }

    public MessagesConversationMember(int i, Boolean bool, Integer num, Boolean bool2, Boolean bool3, Boolean bool4, Integer num2, Integer num3) {
        this.memberId = i;
        this.canKick = bool;
        this.invitedBy = num;
        this.isAdmin = bool2;
        this.isOwner = bool3;
        this.isMessageRequest = bool4;
        this.joinDate = num2;
        this.requestDate = num3;
    }

    public /* synthetic */ MessagesConversationMember(int i, Boolean bool, Integer num, Boolean bool2, Boolean bool3, Boolean bool4, Integer num2, Integer num3, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : bool, (i2 & 4) != 0 ? null : num, (i2 & 8) != 0 ? null : bool2, (i2 & 16) != 0 ? null : bool3, (i2 & 32) != 0 ? null : bool4, (i2 & 64) != 0 ? null : num2, (i2 & 128) == 0 ? num3 : null);
    }

    public final int getMemberId() {
        return this.memberId;
    }

    public final Boolean getCanKick() {
        return this.canKick;
    }

    public final Integer getInvitedBy() {
        return this.invitedBy;
    }

    public final Boolean isAdmin() {
        return this.isAdmin;
    }

    public final Boolean isOwner() {
        return this.isOwner;
    }

    public final Boolean isMessageRequest() {
        return this.isMessageRequest;
    }

    public final Integer getJoinDate() {
        return this.joinDate;
    }

    public final Integer getRequestDate() {
        return this.requestDate;
    }
}
