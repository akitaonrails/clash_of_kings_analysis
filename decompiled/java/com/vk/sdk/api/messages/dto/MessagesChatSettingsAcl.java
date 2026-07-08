package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChatSettingsAcl.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u001e\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0002\b)\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001Ba\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\u0006\u0010\n\u001a\u00020\u0003\u0012\u0006\u0010\u000b\u001a\u00020\u0003\u0012\u0006\u0010\f\u001a\u00020\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000eJ\t\u0010\u001d\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001e\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u001f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\t\u0010 \u001a\u00020\u0003HÆ\u0003J\t\u0010!\u001a\u00020\u0003HÆ\u0003J\t\u0010\"\u001a\u00020\u0003HÆ\u0003J\t\u0010#\u001a\u00020\u0003HÆ\u0003J\t\u0010$\u001a\u00020\u0003HÆ\u0003J\t\u0010%\u001a\u00020\u0003HÆ\u0003J\t\u0010&\u001a\u00020\u0003HÆ\u0003J\t\u0010'\u001a\u00020\u0003HÆ\u0003J~\u0010(\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\b\b\u0002\u0010\n\u001a\u00020\u00032\b\b\u0002\u0010\u000b\u001a\u00020\u00032\b\b\u0002\u0010\f\u001a\u00020\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010)J\u0013\u0010*\u001a\u00020\u00032\b\u0010+\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010,\u001a\u00020-HÖ\u0001J\t\u0010.\u001a\u00020/HÖ\u0001R\u0016\u0010\u000b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0010R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0010R\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0010R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u0014\u0010\u0015R\u0016\u0010\n\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0010R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0010R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0010R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u0010R\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u0010R\u0016\u0010\f\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u0010¨\u00060"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;", "", "canChangeInfo", "", "canChangeInviteLink", "canChangePin", "canInvite", "canPromoteUsers", "canSeeInviteLink", "canModerate", "canCopyChat", "canCall", "canUseMassMentions", "canChangeServiceType", "(ZZZZZZZZZZLjava/lang/Boolean;)V", "getCanCall", "()Z", "getCanChangeInfo", "getCanChangeInviteLink", "getCanChangePin", "getCanChangeServiceType", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getCanCopyChat", "getCanInvite", "getCanModerate", "getCanPromoteUsers", "getCanSeeInviteLink", "getCanUseMassMentions", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ZZZZZZZZZZLjava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;", "equals", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChatSettingsAcl {

    @SerializedName("can_call")
    private final boolean canCall;

    @SerializedName("can_change_info")
    private final boolean canChangeInfo;

    @SerializedName("can_change_invite_link")
    private final boolean canChangeInviteLink;

    @SerializedName("can_change_pin")
    private final boolean canChangePin;

    @SerializedName("can_change_service_type")
    private final Boolean canChangeServiceType;

    @SerializedName("can_copy_chat")
    private final boolean canCopyChat;

    @SerializedName("can_invite")
    private final boolean canInvite;

    @SerializedName("can_moderate")
    private final boolean canModerate;

    @SerializedName("can_promote_users")
    private final boolean canPromoteUsers;

    @SerializedName("can_see_invite_link")
    private final boolean canSeeInviteLink;

    @SerializedName("can_use_mass_mentions")
    private final boolean canUseMassMentions;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final boolean getCanChangeInfo() {
        return this.canChangeInfo;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final boolean getCanUseMassMentions() {
        return this.canUseMassMentions;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Boolean getCanChangeServiceType() {
        return this.canChangeServiceType;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final boolean getCanChangeInviteLink() {
        return this.canChangeInviteLink;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final boolean getCanChangePin() {
        return this.canChangePin;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final boolean getCanInvite() {
        return this.canInvite;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final boolean getCanPromoteUsers() {
        return this.canPromoteUsers;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final boolean getCanSeeInviteLink() {
        return this.canSeeInviteLink;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final boolean getCanModerate() {
        return this.canModerate;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final boolean getCanCopyChat() {
        return this.canCopyChat;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final boolean getCanCall() {
        return this.canCall;
    }

    public final MessagesChatSettingsAcl copy(boolean canChangeInfo, boolean canChangeInviteLink, boolean canChangePin, boolean canInvite, boolean canPromoteUsers, boolean canSeeInviteLink, boolean canModerate, boolean canCopyChat, boolean canCall, boolean canUseMassMentions, Boolean canChangeServiceType) {
        return new MessagesChatSettingsAcl(canChangeInfo, canChangeInviteLink, canChangePin, canInvite, canPromoteUsers, canSeeInviteLink, canModerate, canCopyChat, canCall, canUseMassMentions, canChangeServiceType);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChatSettingsAcl)) {
            return false;
        }
        MessagesChatSettingsAcl messagesChatSettingsAcl = (MessagesChatSettingsAcl) other;
        return this.canChangeInfo == messagesChatSettingsAcl.canChangeInfo && this.canChangeInviteLink == messagesChatSettingsAcl.canChangeInviteLink && this.canChangePin == messagesChatSettingsAcl.canChangePin && this.canInvite == messagesChatSettingsAcl.canInvite && this.canPromoteUsers == messagesChatSettingsAcl.canPromoteUsers && this.canSeeInviteLink == messagesChatSettingsAcl.canSeeInviteLink && this.canModerate == messagesChatSettingsAcl.canModerate && this.canCopyChat == messagesChatSettingsAcl.canCopyChat && this.canCall == messagesChatSettingsAcl.canCall && this.canUseMassMentions == messagesChatSettingsAcl.canUseMassMentions && Intrinsics.areEqual(this.canChangeServiceType, messagesChatSettingsAcl.canChangeServiceType);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v1, types: [int] */
    /* JADX WARN: Type inference failed for: r0v22 */
    /* JADX WARN: Type inference failed for: r0v23 */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1, types: [int] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r2v1, types: [int] */
    /* JADX WARN: Type inference failed for: r2v11, types: [int] */
    /* JADX WARN: Type inference failed for: r2v13, types: [int] */
    /* JADX WARN: Type inference failed for: r2v15, types: [int] */
    /* JADX WARN: Type inference failed for: r2v17 */
    /* JADX WARN: Type inference failed for: r2v18 */
    /* JADX WARN: Type inference failed for: r2v19 */
    /* JADX WARN: Type inference failed for: r2v20 */
    /* JADX WARN: Type inference failed for: r2v21 */
    /* JADX WARN: Type inference failed for: r2v22 */
    /* JADX WARN: Type inference failed for: r2v23 */
    /* JADX WARN: Type inference failed for: r2v24 */
    /* JADX WARN: Type inference failed for: r2v25 */
    /* JADX WARN: Type inference failed for: r2v26 */
    /* JADX WARN: Type inference failed for: r2v27 */
    /* JADX WARN: Type inference failed for: r2v28 */
    /* JADX WARN: Type inference failed for: r2v29 */
    /* JADX WARN: Type inference failed for: r2v3, types: [int] */
    /* JADX WARN: Type inference failed for: r2v30 */
    /* JADX WARN: Type inference failed for: r2v31 */
    /* JADX WARN: Type inference failed for: r2v32 */
    /* JADX WARN: Type inference failed for: r2v5, types: [int] */
    /* JADX WARN: Type inference failed for: r2v7, types: [int] */
    /* JADX WARN: Type inference failed for: r2v9, types: [int] */
    public int hashCode() {
        boolean z = this.canChangeInfo;
        ?? r0 = z;
        if (z) {
            r0 = 1;
        }
        int i = r0 * 31;
        boolean z2 = this.canChangeInviteLink;
        ?? r2 = z2;
        if (z2) {
            r2 = 1;
        }
        int i2 = (i + r2) * 31;
        boolean z3 = this.canChangePin;
        ?? r22 = z3;
        if (z3) {
            r22 = 1;
        }
        int i3 = (i2 + r22) * 31;
        boolean z4 = this.canInvite;
        ?? r23 = z4;
        if (z4) {
            r23 = 1;
        }
        int i4 = (i3 + r23) * 31;
        boolean z5 = this.canPromoteUsers;
        ?? r24 = z5;
        if (z5) {
            r24 = 1;
        }
        int i5 = (i4 + r24) * 31;
        boolean z6 = this.canSeeInviteLink;
        ?? r25 = z6;
        if (z6) {
            r25 = 1;
        }
        int i6 = (i5 + r25) * 31;
        boolean z7 = this.canModerate;
        ?? r26 = z7;
        if (z7) {
            r26 = 1;
        }
        int i7 = (i6 + r26) * 31;
        boolean z8 = this.canCopyChat;
        ?? r27 = z8;
        if (z8) {
            r27 = 1;
        }
        int i8 = (i7 + r27) * 31;
        boolean z9 = this.canCall;
        ?? r28 = z9;
        if (z9) {
            r28 = 1;
        }
        int i9 = (i8 + r28) * 31;
        boolean z10 = this.canUseMassMentions;
        int i10 = (i9 + (z10 ? 1 : z10)) * 31;
        Boolean bool = this.canChangeServiceType;
        return i10 + (bool == null ? 0 : bool.hashCode());
    }

    public String toString() {
        return "MessagesChatSettingsAcl(canChangeInfo=" + this.canChangeInfo + ", canChangeInviteLink=" + this.canChangeInviteLink + ", canChangePin=" + this.canChangePin + ", canInvite=" + this.canInvite + ", canPromoteUsers=" + this.canPromoteUsers + ", canSeeInviteLink=" + this.canSeeInviteLink + ", canModerate=" + this.canModerate + ", canCopyChat=" + this.canCopyChat + ", canCall=" + this.canCall + ", canUseMassMentions=" + this.canUseMassMentions + ", canChangeServiceType=" + this.canChangeServiceType + ')';
    }

    public MessagesChatSettingsAcl(boolean z, boolean z2, boolean z3, boolean z4, boolean z5, boolean z6, boolean z7, boolean z8, boolean z9, boolean z10, Boolean bool) {
        this.canChangeInfo = z;
        this.canChangeInviteLink = z2;
        this.canChangePin = z3;
        this.canInvite = z4;
        this.canPromoteUsers = z5;
        this.canSeeInviteLink = z6;
        this.canModerate = z7;
        this.canCopyChat = z8;
        this.canCall = z9;
        this.canUseMassMentions = z10;
        this.canChangeServiceType = bool;
    }

    public /* synthetic */ MessagesChatSettingsAcl(boolean z, boolean z2, boolean z3, boolean z4, boolean z5, boolean z6, boolean z7, boolean z8, boolean z9, boolean z10, Boolean bool, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(z, z2, z3, z4, z5, z6, z7, z8, z9, z10, (i & 1024) != 0 ? null : bool);
    }

    public final boolean getCanChangeInfo() {
        return this.canChangeInfo;
    }

    public final boolean getCanChangeInviteLink() {
        return this.canChangeInviteLink;
    }

    public final boolean getCanChangePin() {
        return this.canChangePin;
    }

    public final boolean getCanInvite() {
        return this.canInvite;
    }

    public final boolean getCanPromoteUsers() {
        return this.canPromoteUsers;
    }

    public final boolean getCanSeeInviteLink() {
        return this.canSeeInviteLink;
    }

    public final boolean getCanModerate() {
        return this.canModerate;
    }

    public final boolean getCanCopyChat() {
        return this.canCopyChat;
    }

    public final boolean getCanCall() {
        return this.canCall;
    }

    public final boolean getCanUseMassMentions() {
        return this.canUseMassMentions;
    }

    public final Boolean getCanChangeServiceType() {
        return this.canChangeServiceType;
    }
}
