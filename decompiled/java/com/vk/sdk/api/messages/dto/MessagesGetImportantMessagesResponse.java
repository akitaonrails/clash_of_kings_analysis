package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroup;
import com.vk.sdk.api.users.dto.UsersUser;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesGetImportantMessagesResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000<\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BC\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0005¢\u0006\u0002\u0010\u000bJ\t\u0010\u0012\u001a\u00020\u0003HÆ\u0003J\u0011\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J\u0011\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0005HÆ\u0003J\u0011\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0005HÆ\u0003JI\u0010\u0016\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00052\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00052\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u0017\u001a\u00020\u00182\b\u0010\u0019\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001a\u001a\u00020\u001bHÖ\u0001J\t\u0010\u001c\u001a\u00020\u001dHÖ\u0001R\u001e\u0010\t\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\r¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGetImportantMessagesResponse;", "", "messages", "Lcom/vk/sdk/api/messages/dto/MessagesMessagesArray;", "profiles", "", "Lcom/vk/sdk/api/users/dto/UsersUser;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroup;", "conversations", "Lcom/vk/sdk/api/messages/dto/MessagesConversation;", "(Lcom/vk/sdk/api/messages/dto/MessagesMessagesArray;Ljava/util/List;Ljava/util/List;Ljava/util/List;)V", "getConversations", "()Ljava/util/List;", "getGroups", "getMessages", "()Lcom/vk/sdk/api/messages/dto/MessagesMessagesArray;", "getProfiles", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesGetImportantMessagesResponse {

    @SerializedName("conversations")
    private final List<MessagesConversation> conversations;

    @SerializedName("groups")
    private final List<GroupsGroup> groups;

    @SerializedName("messages")
    private final MessagesMessagesArray messages;

    @SerializedName("profiles")
    private final List<UsersUser> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesGetImportantMessagesResponse copy$default(MessagesGetImportantMessagesResponse messagesGetImportantMessagesResponse, MessagesMessagesArray messagesMessagesArray, List list, List list2, List list3, int i, Object obj) {
        if ((i & 1) != 0) {
            messagesMessagesArray = messagesGetImportantMessagesResponse.messages;
        }
        if ((i & 2) != 0) {
            list = messagesGetImportantMessagesResponse.profiles;
        }
        if ((i & 4) != 0) {
            list2 = messagesGetImportantMessagesResponse.groups;
        }
        if ((i & 8) != 0) {
            list3 = messagesGetImportantMessagesResponse.conversations;
        }
        return messagesGetImportantMessagesResponse.copy(messagesMessagesArray, list, list2, list3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesMessagesArray getMessages() {
        return this.messages;
    }

    public final List<UsersUser> component2() {
        return this.profiles;
    }

    public final List<GroupsGroup> component3() {
        return this.groups;
    }

    public final List<MessagesConversation> component4() {
        return this.conversations;
    }

    public final MessagesGetImportantMessagesResponse copy(MessagesMessagesArray messages, List<UsersUser> profiles, List<GroupsGroup> groups, List<MessagesConversation> conversations) {
        Intrinsics.checkNotNullParameter(messages, "messages");
        return new MessagesGetImportantMessagesResponse(messages, profiles, groups, conversations);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesGetImportantMessagesResponse)) {
            return false;
        }
        MessagesGetImportantMessagesResponse messagesGetImportantMessagesResponse = (MessagesGetImportantMessagesResponse) other;
        return Intrinsics.areEqual(this.messages, messagesGetImportantMessagesResponse.messages) && Intrinsics.areEqual(this.profiles, messagesGetImportantMessagesResponse.profiles) && Intrinsics.areEqual(this.groups, messagesGetImportantMessagesResponse.groups) && Intrinsics.areEqual(this.conversations, messagesGetImportantMessagesResponse.conversations);
    }

    public int hashCode() {
        int iHashCode = this.messages.hashCode() * 31;
        List<UsersUser> list = this.profiles;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        List<GroupsGroup> list2 = this.groups;
        int iHashCode3 = (iHashCode2 + (list2 == null ? 0 : list2.hashCode())) * 31;
        List<MessagesConversation> list3 = this.conversations;
        return iHashCode3 + (list3 != null ? list3.hashCode() : 0);
    }

    public String toString() {
        return "MessagesGetImportantMessagesResponse(messages=" + this.messages + ", profiles=" + this.profiles + ", groups=" + this.groups + ", conversations=" + this.conversations + ')';
    }

    public MessagesGetImportantMessagesResponse(MessagesMessagesArray messages, List<UsersUser> list, List<GroupsGroup> list2, List<MessagesConversation> list3) {
        Intrinsics.checkNotNullParameter(messages, "messages");
        this.messages = messages;
        this.profiles = list;
        this.groups = list2;
        this.conversations = list3;
    }

    public /* synthetic */ MessagesGetImportantMessagesResponse(MessagesMessagesArray messagesMessagesArray, List list, List list2, List list3, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesMessagesArray, (i & 2) != 0 ? null : list, (i & 4) != 0 ? null : list2, (i & 8) != 0 ? null : list3);
    }

    public final MessagesMessagesArray getMessages() {
        return this.messages;
    }

    public final List<UsersUser> getProfiles() {
        return this.profiles;
    }

    public final List<GroupsGroup> getGroups() {
        return this.groups;
    }

    public final List<MessagesConversation> getConversations() {
        return this.conversations;
    }
}
