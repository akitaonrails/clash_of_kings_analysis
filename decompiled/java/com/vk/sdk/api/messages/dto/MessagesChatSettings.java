package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChatSettings.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000J\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b5\b\u0086\b\u0018\u00002\u00020\u0001B½\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\f\u0010\b\u001a\b\u0012\u0004\u0012\u00020\n0\t\u0012\u0006\u0010\u000b\u001a\u00020\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012\u0012\u0010\b\u0002\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0015¢\u0006\u0002\u0010\u001cJ\t\u00106\u001a\u00020\u0003HÆ\u0003J\u0011\u00107\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0003J\u0010\u00108\u001a\u0004\u0018\u00010\u0015HÆ\u0003¢\u0006\u0002\u0010'J\u000b\u00109\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u0010\u0010:\u001a\u0004\u0018\u00010\u0015HÆ\u0003¢\u0006\u0002\u0010'J\u000b\u0010;\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010<\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010=\u001a\u0004\u0018\u00010\u0015HÆ\u0003¢\u0006\u0002\u0010'J\t\u0010>\u001a\u00020\u0005HÆ\u0003J\t\u0010?\u001a\u00020\u0007HÆ\u0003J\u000f\u0010@\u001a\b\u0012\u0004\u0012\u00020\n0\tHÆ\u0003J\t\u0010A\u001a\u00020\fHÆ\u0003J\u0010\u0010B\u001a\u0004\u0018\u00010\nHÆ\u0003¢\u0006\u0002\u0010%J\u0010\u0010C\u001a\u0004\u0018\u00010\nHÆ\u0003¢\u0006\u0002\u0010%J\u000b\u0010D\u001a\u0004\u0018\u00010\u0010HÆ\u0003J\u000b\u0010E\u001a\u0004\u0018\u00010\u0012HÆ\u0003JÐ\u0001\u0010F\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\u000e\b\u0002\u0010\b\u001a\b\u0012\u0004\u0012\u00020\n0\t2\b\b\u0002\u0010\u000b\u001a\u00020\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\u0010\b\u0002\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0015HÆ\u0001¢\u0006\u0002\u0010GJ\u0013\u0010H\u001a\u00020\u00152\b\u0010I\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010J\u001a\u00020\nHÖ\u0001J\t\u0010K\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u000b\u001a\u00020\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u001c\u0010\b\u001a\b\u0012\u0004\u0012\u00020\n0\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u001e\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010 R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010&\u001a\u0004\b$\u0010%R\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b\u0018\u0010'R\u001a\u0010\u0014\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b\u0014\u0010'R\u001a\u0010\u001b\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010(\u001a\u0004\b\u001b\u0010'R\u001a\u0010\r\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010&\u001a\u0004\b)\u0010%R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010+R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u00101R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u00103R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u0010#R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u0010#¨\u0006L"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "title", "", "state", "Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsState;", "activeIds", "", "", "acl", "Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;", "membersCount", "friendsCount", "pinnedMessage", "Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;", "photo", "Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;", "adminIds", "isGroupChannel", "", "permissions", "Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPermissions;", "isDisappearing", "theme", "disappearingChatLink", "isService", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsState;Ljava/util/List;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;Ljava/util/List;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPermissions;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)V", "getAcl", "()Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;", "getActiveIds", "()Ljava/util/List;", "getAdminIds", "getDisappearingChatLink", "()Ljava/lang/String;", "getFriendsCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getMembersCount", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPermissions", "()Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPermissions;", "getPhoto", "()Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;", "getPinnedMessage", "()Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;", "getState", "()Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsState;", "getTheme", "getTitle", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsState;Ljava/util/List;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsAcl;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/messages/dto/MessagesPinnedMessage;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;Ljava/util/List;Ljava/lang/Boolean;Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPermissions;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChatSettings;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChatSettings {

    @SerializedName("acl")
    private final MessagesChatSettingsAcl acl;

    @SerializedName("active_ids")
    private final List<Integer> activeIds;

    @SerializedName("admin_ids")
    private final List<Integer> adminIds;

    @SerializedName("disappearing_chat_link")
    private final String disappearingChatLink;

    @SerializedName("friends_count")
    private final Integer friendsCount;

    @SerializedName("is_disappearing")
    private final Boolean isDisappearing;

    @SerializedName("is_group_channel")
    private final Boolean isGroupChannel;

    @SerializedName("is_service")
    private final Boolean isService;

    @SerializedName("members_count")
    private final Integer membersCount;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("permissions")
    private final MessagesChatSettingsPermissions permissions;

    @SerializedName("photo")
    private final MessagesChatSettingsPhoto photo;

    @SerializedName("pinned_message")
    private final MessagesPinnedMessage pinnedMessage;

    @SerializedName("state")
    private final MessagesChatSettingsState state;

    @SerializedName("theme")
    private final String theme;

    @SerializedName("title")
    private final String title;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final List<Integer> component10() {
        return this.adminIds;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Boolean getIsGroupChannel() {
        return this.isGroupChannel;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final MessagesChatSettingsPermissions getPermissions() {
        return this.permissions;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Boolean getIsDisappearing() {
        return this.isDisappearing;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final String getTheme() {
        return this.theme;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final String getDisappearingChatLink() {
        return this.disappearingChatLink;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Boolean getIsService() {
        return this.isService;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final MessagesChatSettingsState getState() {
        return this.state;
    }

    public final List<Integer> component4() {
        return this.activeIds;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final MessagesChatSettingsAcl getAcl() {
        return this.acl;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getMembersCount() {
        return this.membersCount;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getFriendsCount() {
        return this.friendsCount;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final MessagesPinnedMessage getPinnedMessage() {
        return this.pinnedMessage;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final MessagesChatSettingsPhoto getPhoto() {
        return this.photo;
    }

    public final MessagesChatSettings copy(UserId ownerId, String title, MessagesChatSettingsState state, List<Integer> activeIds, MessagesChatSettingsAcl acl, Integer membersCount, Integer friendsCount, MessagesPinnedMessage pinnedMessage, MessagesChatSettingsPhoto photo, List<Integer> adminIds, Boolean isGroupChannel, MessagesChatSettingsPermissions permissions, Boolean isDisappearing, String theme, String disappearingChatLink, Boolean isService) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(state, "state");
        Intrinsics.checkNotNullParameter(activeIds, "activeIds");
        Intrinsics.checkNotNullParameter(acl, "acl");
        return new MessagesChatSettings(ownerId, title, state, activeIds, acl, membersCount, friendsCount, pinnedMessage, photo, adminIds, isGroupChannel, permissions, isDisappearing, theme, disappearingChatLink, isService);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChatSettings)) {
            return false;
        }
        MessagesChatSettings messagesChatSettings = (MessagesChatSettings) other;
        return Intrinsics.areEqual(this.ownerId, messagesChatSettings.ownerId) && Intrinsics.areEqual(this.title, messagesChatSettings.title) && this.state == messagesChatSettings.state && Intrinsics.areEqual(this.activeIds, messagesChatSettings.activeIds) && Intrinsics.areEqual(this.acl, messagesChatSettings.acl) && Intrinsics.areEqual(this.membersCount, messagesChatSettings.membersCount) && Intrinsics.areEqual(this.friendsCount, messagesChatSettings.friendsCount) && Intrinsics.areEqual(this.pinnedMessage, messagesChatSettings.pinnedMessage) && Intrinsics.areEqual(this.photo, messagesChatSettings.photo) && Intrinsics.areEqual(this.adminIds, messagesChatSettings.adminIds) && Intrinsics.areEqual(this.isGroupChannel, messagesChatSettings.isGroupChannel) && Intrinsics.areEqual(this.permissions, messagesChatSettings.permissions) && Intrinsics.areEqual(this.isDisappearing, messagesChatSettings.isDisappearing) && Intrinsics.areEqual(this.theme, messagesChatSettings.theme) && Intrinsics.areEqual(this.disappearingChatLink, messagesChatSettings.disappearingChatLink) && Intrinsics.areEqual(this.isService, messagesChatSettings.isService);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.ownerId.hashCode() * 31) + this.title.hashCode()) * 31) + this.state.hashCode()) * 31) + this.activeIds.hashCode()) * 31) + this.acl.hashCode()) * 31;
        Integer num = this.membersCount;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.friendsCount;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        MessagesPinnedMessage messagesPinnedMessage = this.pinnedMessage;
        int iHashCode4 = (iHashCode3 + (messagesPinnedMessage == null ? 0 : messagesPinnedMessage.hashCode())) * 31;
        MessagesChatSettingsPhoto messagesChatSettingsPhoto = this.photo;
        int iHashCode5 = (iHashCode4 + (messagesChatSettingsPhoto == null ? 0 : messagesChatSettingsPhoto.hashCode())) * 31;
        List<Integer> list = this.adminIds;
        int iHashCode6 = (iHashCode5 + (list == null ? 0 : list.hashCode())) * 31;
        Boolean bool = this.isGroupChannel;
        int iHashCode7 = (iHashCode6 + (bool == null ? 0 : bool.hashCode())) * 31;
        MessagesChatSettingsPermissions messagesChatSettingsPermissions = this.permissions;
        int iHashCode8 = (iHashCode7 + (messagesChatSettingsPermissions == null ? 0 : messagesChatSettingsPermissions.hashCode())) * 31;
        Boolean bool2 = this.isDisappearing;
        int iHashCode9 = (iHashCode8 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        String str = this.theme;
        int iHashCode10 = (iHashCode9 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.disappearingChatLink;
        int iHashCode11 = (iHashCode10 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Boolean bool3 = this.isService;
        return iHashCode11 + (bool3 != null ? bool3.hashCode() : 0);
    }

    public String toString() {
        return "MessagesChatSettings(ownerId=" + this.ownerId + ", title=" + this.title + ", state=" + this.state + ", activeIds=" + this.activeIds + ", acl=" + this.acl + ", membersCount=" + this.membersCount + ", friendsCount=" + this.friendsCount + ", pinnedMessage=" + this.pinnedMessage + ", photo=" + this.photo + ", adminIds=" + this.adminIds + ", isGroupChannel=" + this.isGroupChannel + ", permissions=" + this.permissions + ", isDisappearing=" + this.isDisappearing + ", theme=" + this.theme + ", disappearingChatLink=" + this.disappearingChatLink + ", isService=" + this.isService + ')';
    }

    public MessagesChatSettings(UserId ownerId, String title, MessagesChatSettingsState state, List<Integer> activeIds, MessagesChatSettingsAcl acl, Integer num, Integer num2, MessagesPinnedMessage messagesPinnedMessage, MessagesChatSettingsPhoto messagesChatSettingsPhoto, List<Integer> list, Boolean bool, MessagesChatSettingsPermissions messagesChatSettingsPermissions, Boolean bool2, String str, String str2, Boolean bool3) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(state, "state");
        Intrinsics.checkNotNullParameter(activeIds, "activeIds");
        Intrinsics.checkNotNullParameter(acl, "acl");
        this.ownerId = ownerId;
        this.title = title;
        this.state = state;
        this.activeIds = activeIds;
        this.acl = acl;
        this.membersCount = num;
        this.friendsCount = num2;
        this.pinnedMessage = messagesPinnedMessage;
        this.photo = messagesChatSettingsPhoto;
        this.adminIds = list;
        this.isGroupChannel = bool;
        this.permissions = messagesChatSettingsPermissions;
        this.isDisappearing = bool2;
        this.theme = str;
        this.disappearingChatLink = str2;
        this.isService = bool3;
    }

    public /* synthetic */ MessagesChatSettings(UserId userId, String str, MessagesChatSettingsState messagesChatSettingsState, List list, MessagesChatSettingsAcl messagesChatSettingsAcl, Integer num, Integer num2, MessagesPinnedMessage messagesPinnedMessage, MessagesChatSettingsPhoto messagesChatSettingsPhoto, List list2, Boolean bool, MessagesChatSettingsPermissions messagesChatSettingsPermissions, Boolean bool2, String str2, String str3, Boolean bool3, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(userId, str, messagesChatSettingsState, list, messagesChatSettingsAcl, (i & 32) != 0 ? null : num, (i & 64) != 0 ? null : num2, (i & 128) != 0 ? null : messagesPinnedMessage, (i & 256) != 0 ? null : messagesChatSettingsPhoto, (i & 512) != 0 ? null : list2, (i & 1024) != 0 ? null : bool, (i & 2048) != 0 ? null : messagesChatSettingsPermissions, (i & 4096) != 0 ? null : bool2, (i & 8192) != 0 ? null : str2, (i & 16384) != 0 ? null : str3, (i & 32768) != 0 ? null : bool3);
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getTitle() {
        return this.title;
    }

    public final MessagesChatSettingsState getState() {
        return this.state;
    }

    public final List<Integer> getActiveIds() {
        return this.activeIds;
    }

    public final MessagesChatSettingsAcl getAcl() {
        return this.acl;
    }

    public final Integer getMembersCount() {
        return this.membersCount;
    }

    public final Integer getFriendsCount() {
        return this.friendsCount;
    }

    public final MessagesPinnedMessage getPinnedMessage() {
        return this.pinnedMessage;
    }

    public final MessagesChatSettingsPhoto getPhoto() {
        return this.photo;
    }

    public final List<Integer> getAdminIds() {
        return this.adminIds;
    }

    public final Boolean isGroupChannel() {
        return this.isGroupChannel;
    }

    public final MessagesChatSettingsPermissions getPermissions() {
        return this.permissions;
    }

    public final Boolean isDisappearing() {
        return this.isDisappearing;
    }

    public final String getTheme() {
        return this.theme;
    }

    public final String getDisappearingChatLink() {
        return this.disappearingChatLink;
    }

    public final Boolean isService() {
        return this.isService;
    }
}
