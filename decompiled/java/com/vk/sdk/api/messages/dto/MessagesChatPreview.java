package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChatPreview.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010 \n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u001c\b\u0086\b\u0018\u00002\u00020\u0001B_\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\rJ\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u0010\u0010\u001b\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001c\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u0011\u0010\u001d\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\bHÆ\u0003J\u0010\u0010\u001e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u001f\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u0010\u0010 \u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011Jh\u0010!\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\"J\u0013\u0010#\u001a\u00020\u00052\b\u0010$\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010%\u001a\u00020\u0003HÖ\u0001J\t\u0010&\u001a\u00020\u000bHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\f\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\f\u0010\u0011R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0013\u0010\u0011R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u0014\u0010\u000fR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u0017\u0010\u000fR\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019¨\u0006'"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChatPreview;", "", "adminId", "", "joined", "", "localId", "members", "", "membersCount", "title", "", "isMember", "(Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;)V", "getAdminId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getJoined", "getLocalId", "getMembers", "()Ljava/util/List;", "getMembersCount", "getTitle", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "(Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChatPreview;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChatPreview {

    @SerializedName("admin_id")
    private final Integer adminId;

    @SerializedName("is_member")
    private final Boolean isMember;

    @SerializedName("joined")
    private final Boolean joined;

    @SerializedName("local_id")
    private final Integer localId;

    @SerializedName("members")
    private final List<Integer> members;

    @SerializedName("members_count")
    private final Integer membersCount;

    @SerializedName("title")
    private final String title;

    public MessagesChatPreview() {
        this(null, null, null, null, null, null, null, 127, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesChatPreview copy$default(MessagesChatPreview messagesChatPreview, Integer num, Boolean bool, Integer num2, List list, Integer num3, String str, Boolean bool2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = messagesChatPreview.adminId;
        }
        if ((i & 2) != 0) {
            bool = messagesChatPreview.joined;
        }
        Boolean bool3 = bool;
        if ((i & 4) != 0) {
            num2 = messagesChatPreview.localId;
        }
        Integer num4 = num2;
        if ((i & 8) != 0) {
            list = messagesChatPreview.members;
        }
        List list2 = list;
        if ((i & 16) != 0) {
            num3 = messagesChatPreview.membersCount;
        }
        Integer num5 = num3;
        if ((i & 32) != 0) {
            str = messagesChatPreview.title;
        }
        String str2 = str;
        if ((i & 64) != 0) {
            bool2 = messagesChatPreview.isMember;
        }
        return messagesChatPreview.copy(num, bool3, num4, list2, num5, str2, bool2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getAdminId() {
        return this.adminId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Boolean getJoined() {
        return this.joined;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getLocalId() {
        return this.localId;
    }

    public final List<Integer> component4() {
        return this.members;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getMembersCount() {
        return this.membersCount;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getIsMember() {
        return this.isMember;
    }

    public final MessagesChatPreview copy(Integer adminId, Boolean joined, Integer localId, List<Integer> members, Integer membersCount, String title, Boolean isMember) {
        return new MessagesChatPreview(adminId, joined, localId, members, membersCount, title, isMember);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChatPreview)) {
            return false;
        }
        MessagesChatPreview messagesChatPreview = (MessagesChatPreview) other;
        return Intrinsics.areEqual(this.adminId, messagesChatPreview.adminId) && Intrinsics.areEqual(this.joined, messagesChatPreview.joined) && Intrinsics.areEqual(this.localId, messagesChatPreview.localId) && Intrinsics.areEqual(this.members, messagesChatPreview.members) && Intrinsics.areEqual(this.membersCount, messagesChatPreview.membersCount) && Intrinsics.areEqual(this.title, messagesChatPreview.title) && Intrinsics.areEqual(this.isMember, messagesChatPreview.isMember);
    }

    public int hashCode() {
        Integer num = this.adminId;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Boolean bool = this.joined;
        int iHashCode2 = (iHashCode + (bool == null ? 0 : bool.hashCode())) * 31;
        Integer num2 = this.localId;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        List<Integer> list = this.members;
        int iHashCode4 = (iHashCode3 + (list == null ? 0 : list.hashCode())) * 31;
        Integer num3 = this.membersCount;
        int iHashCode5 = (iHashCode4 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str = this.title;
        int iHashCode6 = (iHashCode5 + (str == null ? 0 : str.hashCode())) * 31;
        Boolean bool2 = this.isMember;
        return iHashCode6 + (bool2 != null ? bool2.hashCode() : 0);
    }

    public String toString() {
        return "MessagesChatPreview(adminId=" + this.adminId + ", joined=" + this.joined + ", localId=" + this.localId + ", members=" + this.members + ", membersCount=" + this.membersCount + ", title=" + this.title + ", isMember=" + this.isMember + ')';
    }

    public MessagesChatPreview(Integer num, Boolean bool, Integer num2, List<Integer> list, Integer num3, String str, Boolean bool2) {
        this.adminId = num;
        this.joined = bool;
        this.localId = num2;
        this.members = list;
        this.membersCount = num3;
        this.title = str;
        this.isMember = bool2;
    }

    public /* synthetic */ MessagesChatPreview(Integer num, Boolean bool, Integer num2, List list, Integer num3, String str, Boolean bool2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : bool, (i & 4) != 0 ? null : num2, (i & 8) != 0 ? null : list, (i & 16) != 0 ? null : num3, (i & 32) != 0 ? null : str, (i & 64) != 0 ? null : bool2);
    }

    public final Integer getAdminId() {
        return this.adminId;
    }

    public final Boolean getJoined() {
        return this.joined;
    }

    public final Integer getLocalId() {
        return this.localId;
    }

    public final List<Integer> getMembers() {
        return this.members;
    }

    public final Integer getMembersCount() {
        return this.membersCount;
    }

    public final String getTitle() {
        return this.title;
    }

    public final Boolean isMember() {
        return this.isMember;
    }
}
