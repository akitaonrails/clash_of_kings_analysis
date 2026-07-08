package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChatRestrictions.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u001e\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0016\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\bJ\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJJ\u0010\u0015\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0016J\u0013\u0010\u0017\u001a\u00020\u00032\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u001aHÖ\u0001J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\t\u0010\nR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\f\u0010\nR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\r\u0010\nR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\u000e\u0010\nR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\u000f\u0010\n¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChatRestrictions;", "", "adminsPromoteUsers", "", "onlyAdminsEditInfo", "onlyAdminsEditPin", "onlyAdminsInvite", "onlyAdminsKick", "(Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)V", "getAdminsPromoteUsers", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getOnlyAdminsEditInfo", "getOnlyAdminsEditPin", "getOnlyAdminsInvite", "getOnlyAdminsKick", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChatRestrictions;", "equals", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChatRestrictions {

    @SerializedName("admins_promote_users")
    private final Boolean adminsPromoteUsers;

    @SerializedName("only_admins_edit_info")
    private final Boolean onlyAdminsEditInfo;

    @SerializedName("only_admins_edit_pin")
    private final Boolean onlyAdminsEditPin;

    @SerializedName("only_admins_invite")
    private final Boolean onlyAdminsInvite;

    @SerializedName("only_admins_kick")
    private final Boolean onlyAdminsKick;

    public MessagesChatRestrictions() {
        this(null, null, null, null, null, 31, null);
    }

    public static /* synthetic */ MessagesChatRestrictions copy$default(MessagesChatRestrictions messagesChatRestrictions, Boolean bool, Boolean bool2, Boolean bool3, Boolean bool4, Boolean bool5, int i, Object obj) {
        if ((i & 1) != 0) {
            bool = messagesChatRestrictions.adminsPromoteUsers;
        }
        if ((i & 2) != 0) {
            bool2 = messagesChatRestrictions.onlyAdminsEditInfo;
        }
        Boolean bool6 = bool2;
        if ((i & 4) != 0) {
            bool3 = messagesChatRestrictions.onlyAdminsEditPin;
        }
        Boolean bool7 = bool3;
        if ((i & 8) != 0) {
            bool4 = messagesChatRestrictions.onlyAdminsInvite;
        }
        Boolean bool8 = bool4;
        if ((i & 16) != 0) {
            bool5 = messagesChatRestrictions.onlyAdminsKick;
        }
        return messagesChatRestrictions.copy(bool, bool6, bool7, bool8, bool5);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Boolean getAdminsPromoteUsers() {
        return this.adminsPromoteUsers;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Boolean getOnlyAdminsEditInfo() {
        return this.onlyAdminsEditInfo;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Boolean getOnlyAdminsEditPin() {
        return this.onlyAdminsEditPin;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Boolean getOnlyAdminsInvite() {
        return this.onlyAdminsInvite;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Boolean getOnlyAdminsKick() {
        return this.onlyAdminsKick;
    }

    public final MessagesChatRestrictions copy(Boolean adminsPromoteUsers, Boolean onlyAdminsEditInfo, Boolean onlyAdminsEditPin, Boolean onlyAdminsInvite, Boolean onlyAdminsKick) {
        return new MessagesChatRestrictions(adminsPromoteUsers, onlyAdminsEditInfo, onlyAdminsEditPin, onlyAdminsInvite, onlyAdminsKick);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChatRestrictions)) {
            return false;
        }
        MessagesChatRestrictions messagesChatRestrictions = (MessagesChatRestrictions) other;
        return Intrinsics.areEqual(this.adminsPromoteUsers, messagesChatRestrictions.adminsPromoteUsers) && Intrinsics.areEqual(this.onlyAdminsEditInfo, messagesChatRestrictions.onlyAdminsEditInfo) && Intrinsics.areEqual(this.onlyAdminsEditPin, messagesChatRestrictions.onlyAdminsEditPin) && Intrinsics.areEqual(this.onlyAdminsInvite, messagesChatRestrictions.onlyAdminsInvite) && Intrinsics.areEqual(this.onlyAdminsKick, messagesChatRestrictions.onlyAdminsKick);
    }

    public int hashCode() {
        Boolean bool = this.adminsPromoteUsers;
        int iHashCode = (bool == null ? 0 : bool.hashCode()) * 31;
        Boolean bool2 = this.onlyAdminsEditInfo;
        int iHashCode2 = (iHashCode + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.onlyAdminsEditPin;
        int iHashCode3 = (iHashCode2 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        Boolean bool4 = this.onlyAdminsInvite;
        int iHashCode4 = (iHashCode3 + (bool4 == null ? 0 : bool4.hashCode())) * 31;
        Boolean bool5 = this.onlyAdminsKick;
        return iHashCode4 + (bool5 != null ? bool5.hashCode() : 0);
    }

    public String toString() {
        return "MessagesChatRestrictions(adminsPromoteUsers=" + this.adminsPromoteUsers + ", onlyAdminsEditInfo=" + this.onlyAdminsEditInfo + ", onlyAdminsEditPin=" + this.onlyAdminsEditPin + ", onlyAdminsInvite=" + this.onlyAdminsInvite + ", onlyAdminsKick=" + this.onlyAdminsKick + ')';
    }

    public MessagesChatRestrictions(Boolean bool, Boolean bool2, Boolean bool3, Boolean bool4, Boolean bool5) {
        this.adminsPromoteUsers = bool;
        this.onlyAdminsEditInfo = bool2;
        this.onlyAdminsEditPin = bool3;
        this.onlyAdminsInvite = bool4;
        this.onlyAdminsKick = bool5;
    }

    public /* synthetic */ MessagesChatRestrictions(Boolean bool, Boolean bool2, Boolean bool3, Boolean bool4, Boolean bool5, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : bool, (i & 2) != 0 ? null : bool2, (i & 4) != 0 ? null : bool3, (i & 8) != 0 ? null : bool4, (i & 16) != 0 ? null : bool5);
    }

    public final Boolean getAdminsPromoteUsers() {
        return this.adminsPromoteUsers;
    }

    public final Boolean getOnlyAdminsEditInfo() {
        return this.onlyAdminsEditInfo;
    }

    public final Boolean getOnlyAdminsEditPin() {
        return this.onlyAdminsEditPin;
    }

    public final Boolean getOnlyAdminsInvite() {
        return this.onlyAdminsInvite;
    }

    public final Boolean getOnlyAdminsKick() {
        return this.onlyAdminsKick;
    }
}
