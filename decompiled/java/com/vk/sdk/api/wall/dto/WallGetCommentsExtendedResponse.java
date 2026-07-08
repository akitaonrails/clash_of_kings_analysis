package com.vk.sdk.api.wall.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroup;
import com.vk.sdk.api.users.dto.UsersUser;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallGetCommentsExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00004\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b \n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001Bg\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u0005\u0012\f\u0010\t\u001a\b\u0012\u0004\u0012\u00020\n0\u0005\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0010J\t\u0010\u001f\u001a\u00020\u0003HÆ\u0003J\u000f\u0010 \u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\u000f\u0010!\u001a\b\u0012\u0004\u0012\u00020\b0\u0005HÆ\u0003J\u000f\u0010\"\u001a\b\u0012\u0004\u0012\u00020\n0\u0005HÆ\u0003J\u0010\u0010#\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010$\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010%\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010&\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0017Jx\u0010'\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\u000e\b\u0002\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u00052\u000e\b\u0002\u0010\t\u001a\b\u0012\u0004\u0012\u00020\n0\u00052\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010(J\u0013\u0010)\u001a\u00020\f2\b\u0010*\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010+\u001a\u00020\u0003HÖ\u0001J\t\u0010,\u001a\u00020-HÖ\u0001R\u001a\u0010\r\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0018\u001a\u0004\b\u0016\u0010\u0017R\u001c\u0010\t\u001a\b\u0012\u0004\u0012\u00020\n0\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u001aR\u001a\u0010\u000e\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u001b\u0010\u0012R\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001aR\u001c\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001aR\u001a\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u001e\u0010\u0012¨\u0006."}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallGetCommentsExtendedResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/wall/dto/WallWallComment;", "profiles", "Lcom/vk/sdk/api/users/dto/UsersUser;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroup;", "showReplyButton", "", "canPost", "groupsCanPost", "currentLevelCount", "(ILjava/util/List;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;)V", "getCanPost", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getCount", "()I", "getCurrentLevelCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getGroups", "()Ljava/util/List;", "getGroupsCanPost", "getItems", "getProfiles", "getShowReplyButton", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "(ILjava/util/List;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;)Lcom/vk/sdk/api/wall/dto/WallGetCommentsExtendedResponse;", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallGetCommentsExtendedResponse {

    @SerializedName("can_post")
    private final Boolean canPost;

    @SerializedName("count")
    private final int count;

    @SerializedName("current_level_count")
    private final Integer currentLevelCount;

    @SerializedName("groups")
    private final List<GroupsGroup> groups;

    @SerializedName("groups_can_post")
    private final Boolean groupsCanPost;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<WallWallComment> items;

    @SerializedName("profiles")
    private final List<UsersUser> profiles;

    @SerializedName("show_reply_button")
    private final Boolean showReplyButton;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<WallWallComment> component2() {
        return this.items;
    }

    public final List<UsersUser> component3() {
        return this.profiles;
    }

    public final List<GroupsGroup> component4() {
        return this.groups;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Boolean getShowReplyButton() {
        return this.showReplyButton;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Boolean getCanPost() {
        return this.canPost;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getCurrentLevelCount() {
        return this.currentLevelCount;
    }

    public final WallGetCommentsExtendedResponse copy(int count, List<WallWallComment> items, List<UsersUser> profiles, List<GroupsGroup> groups, Boolean showReplyButton, Boolean canPost, Boolean groupsCanPost, Integer currentLevelCount) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        Intrinsics.checkNotNullParameter(groups, "groups");
        return new WallGetCommentsExtendedResponse(count, items, profiles, groups, showReplyButton, canPost, groupsCanPost, currentLevelCount);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallGetCommentsExtendedResponse)) {
            return false;
        }
        WallGetCommentsExtendedResponse wallGetCommentsExtendedResponse = (WallGetCommentsExtendedResponse) other;
        return this.count == wallGetCommentsExtendedResponse.count && Intrinsics.areEqual(this.items, wallGetCommentsExtendedResponse.items) && Intrinsics.areEqual(this.profiles, wallGetCommentsExtendedResponse.profiles) && Intrinsics.areEqual(this.groups, wallGetCommentsExtendedResponse.groups) && Intrinsics.areEqual(this.showReplyButton, wallGetCommentsExtendedResponse.showReplyButton) && Intrinsics.areEqual(this.canPost, wallGetCommentsExtendedResponse.canPost) && Intrinsics.areEqual(this.groupsCanPost, wallGetCommentsExtendedResponse.groupsCanPost) && Intrinsics.areEqual(this.currentLevelCount, wallGetCommentsExtendedResponse.currentLevelCount);
    }

    public int hashCode() {
        int iHashCode = ((((((this.count * 31) + this.items.hashCode()) * 31) + this.profiles.hashCode()) * 31) + this.groups.hashCode()) * 31;
        Boolean bool = this.showReplyButton;
        int iHashCode2 = (iHashCode + (bool == null ? 0 : bool.hashCode())) * 31;
        Boolean bool2 = this.canPost;
        int iHashCode3 = (iHashCode2 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.groupsCanPost;
        int iHashCode4 = (iHashCode3 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        Integer num = this.currentLevelCount;
        return iHashCode4 + (num != null ? num.hashCode() : 0);
    }

    public String toString() {
        return "WallGetCommentsExtendedResponse(count=" + this.count + ", items=" + this.items + ", profiles=" + this.profiles + ", groups=" + this.groups + ", showReplyButton=" + this.showReplyButton + ", canPost=" + this.canPost + ", groupsCanPost=" + this.groupsCanPost + ", currentLevelCount=" + this.currentLevelCount + ')';
    }

    public WallGetCommentsExtendedResponse(int i, List<WallWallComment> items, List<UsersUser> profiles, List<GroupsGroup> groups, Boolean bool, Boolean bool2, Boolean bool3, Integer num) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        Intrinsics.checkNotNullParameter(groups, "groups");
        this.count = i;
        this.items = items;
        this.profiles = profiles;
        this.groups = groups;
        this.showReplyButton = bool;
        this.canPost = bool2;
        this.groupsCanPost = bool3;
        this.currentLevelCount = num;
    }

    public /* synthetic */ WallGetCommentsExtendedResponse(int i, List list, List list2, List list3, Boolean bool, Boolean bool2, Boolean bool3, Integer num, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, list, list2, list3, (i2 & 16) != 0 ? null : bool, (i2 & 32) != 0 ? null : bool2, (i2 & 64) != 0 ? null : bool3, (i2 & 128) != 0 ? null : num);
    }

    public final int getCount() {
        return this.count;
    }

    public final List<WallWallComment> getItems() {
        return this.items;
    }

    public final List<UsersUser> getProfiles() {
        return this.profiles;
    }

    public final List<GroupsGroup> getGroups() {
        return this.groups;
    }

    public final Boolean getShowReplyButton() {
        return this.showReplyButton;
    }

    public final Boolean getCanPost() {
        return this.canPost;
    }

    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    public final Integer getCurrentLevelCount() {
        return this.currentLevelCount;
    }
}
