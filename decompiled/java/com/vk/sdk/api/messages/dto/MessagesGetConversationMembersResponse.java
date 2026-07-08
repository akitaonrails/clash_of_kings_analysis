package com.vk.sdk.api.messages.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroupFull;
import com.vk.sdk.api.users.dto.UsersUserFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesGetConversationMembersResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000<\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0010\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BK\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0005¢\u0006\u0002\u0010\rJ\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0011\u0010\u0019\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0005HÆ\u0003J\u0011\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0005HÆ\u0003JS\u0010\u001b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u00052\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001J\t\u0010 \u001a\u00020!HÖ\u0001R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u001e\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0013R\u001e\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0013¨\u0006\""}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGetConversationMembersResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/messages/dto/MessagesConversationMember;", "chatRestrictions", "Lcom/vk/sdk/api/messages/dto/MessagesChatRestrictions;", "profiles", "Lcom/vk/sdk/api/users/dto/UsersUserFull;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFull;", "(ILjava/util/List;Lcom/vk/sdk/api/messages/dto/MessagesChatRestrictions;Ljava/util/List;Ljava/util/List;)V", "getChatRestrictions", "()Lcom/vk/sdk/api/messages/dto/MessagesChatRestrictions;", "getCount", "()I", "getGroups", "()Ljava/util/List;", "getItems", "getProfiles", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesGetConversationMembersResponse {

    @SerializedName("chat_restrictions")
    private final MessagesChatRestrictions chatRestrictions;

    @SerializedName("count")
    private final int count;

    @SerializedName("groups")
    private final List<GroupsGroupFull> groups;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<MessagesConversationMember> items;

    @SerializedName("profiles")
    private final List<UsersUserFull> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesGetConversationMembersResponse copy$default(MessagesGetConversationMembersResponse messagesGetConversationMembersResponse, int i, List list, MessagesChatRestrictions messagesChatRestrictions, List list2, List list3, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = messagesGetConversationMembersResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = messagesGetConversationMembersResponse.items;
        }
        List list4 = list;
        if ((i2 & 4) != 0) {
            messagesChatRestrictions = messagesGetConversationMembersResponse.chatRestrictions;
        }
        MessagesChatRestrictions messagesChatRestrictions2 = messagesChatRestrictions;
        if ((i2 & 8) != 0) {
            list2 = messagesGetConversationMembersResponse.profiles;
        }
        List list5 = list2;
        if ((i2 & 16) != 0) {
            list3 = messagesGetConversationMembersResponse.groups;
        }
        return messagesGetConversationMembersResponse.copy(i, list4, messagesChatRestrictions2, list5, list3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<MessagesConversationMember> component2() {
        return this.items;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final MessagesChatRestrictions getChatRestrictions() {
        return this.chatRestrictions;
    }

    public final List<UsersUserFull> component4() {
        return this.profiles;
    }

    public final List<GroupsGroupFull> component5() {
        return this.groups;
    }

    public final MessagesGetConversationMembersResponse copy(int count, List<MessagesConversationMember> items, MessagesChatRestrictions chatRestrictions, List<UsersUserFull> profiles, List<GroupsGroupFull> groups) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new MessagesGetConversationMembersResponse(count, items, chatRestrictions, profiles, groups);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesGetConversationMembersResponse)) {
            return false;
        }
        MessagesGetConversationMembersResponse messagesGetConversationMembersResponse = (MessagesGetConversationMembersResponse) other;
        return this.count == messagesGetConversationMembersResponse.count && Intrinsics.areEqual(this.items, messagesGetConversationMembersResponse.items) && Intrinsics.areEqual(this.chatRestrictions, messagesGetConversationMembersResponse.chatRestrictions) && Intrinsics.areEqual(this.profiles, messagesGetConversationMembersResponse.profiles) && Intrinsics.areEqual(this.groups, messagesGetConversationMembersResponse.groups);
    }

    public int hashCode() {
        int iHashCode = ((this.count * 31) + this.items.hashCode()) * 31;
        MessagesChatRestrictions messagesChatRestrictions = this.chatRestrictions;
        int iHashCode2 = (iHashCode + (messagesChatRestrictions == null ? 0 : messagesChatRestrictions.hashCode())) * 31;
        List<UsersUserFull> list = this.profiles;
        int iHashCode3 = (iHashCode2 + (list == null ? 0 : list.hashCode())) * 31;
        List<GroupsGroupFull> list2 = this.groups;
        return iHashCode3 + (list2 != null ? list2.hashCode() : 0);
    }

    public String toString() {
        return "MessagesGetConversationMembersResponse(count=" + this.count + ", items=" + this.items + ", chatRestrictions=" + this.chatRestrictions + ", profiles=" + this.profiles + ", groups=" + this.groups + ')';
    }

    public MessagesGetConversationMembersResponse(int i, List<MessagesConversationMember> items, MessagesChatRestrictions messagesChatRestrictions, List<UsersUserFull> list, List<GroupsGroupFull> list2) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
        this.chatRestrictions = messagesChatRestrictions;
        this.profiles = list;
        this.groups = list2;
    }

    public /* synthetic */ MessagesGetConversationMembersResponse(int i, List list, MessagesChatRestrictions messagesChatRestrictions, List list2, List list3, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, list, (i2 & 4) != 0 ? null : messagesChatRestrictions, (i2 & 8) != 0 ? null : list2, (i2 & 16) != 0 ? null : list3);
    }

    public final int getCount() {
        return this.count;
    }

    public final List<MessagesConversationMember> getItems() {
        return this.items;
    }

    public final MessagesChatRestrictions getChatRestrictions() {
        return this.chatRestrictions;
    }

    public final List<UsersUserFull> getProfiles() {
        return this.profiles;
    }

    public final List<GroupsGroupFull> getGroups() {
        return this.groups;
    }
}
