package com.vk.sdk.api.wall.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroup;
import com.vk.sdk.api.users.dto.UsersUser;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallGetCommentExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\n\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B/\u0012\f\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003\u0012\f\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00060\u0003\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u0003¢\u0006\u0002\u0010\tJ\u000f\u0010\u000e\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003HÆ\u0003J\u000f\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00060\u0003HÆ\u0003J\u000f\u0010\u0010\u001a\b\u0012\u0004\u0012\u00020\b0\u0003HÆ\u0003J9\u0010\u0011\u001a\u00020\u00002\u000e\b\u0002\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00032\u000e\b\u0002\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00060\u00032\u000e\b\u0002\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u0003HÆ\u0001J\u0013\u0010\u0012\u001a\u00020\u00132\b\u0010\u0014\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001J\t\u0010\u0017\u001a\u00020\u0018HÖ\u0001R\u001c\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\b0\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001c\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\u000bR\u001c\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00060\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000b¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallGetCommentExtendedResponse;", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/wall/dto/WallWallComment;", "profiles", "Lcom/vk/sdk/api/users/dto/UsersUser;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroup;", "(Ljava/util/List;Ljava/util/List;Ljava/util/List;)V", "getGroups", "()Ljava/util/List;", "getItems", "getProfiles", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallGetCommentExtendedResponse {

    @SerializedName("groups")
    private final List<GroupsGroup> groups;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<WallWallComment> items;

    @SerializedName("profiles")
    private final List<UsersUser> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ WallGetCommentExtendedResponse copy$default(WallGetCommentExtendedResponse wallGetCommentExtendedResponse, List list, List list2, List list3, int i, Object obj) {
        if ((i & 1) != 0) {
            list = wallGetCommentExtendedResponse.items;
        }
        if ((i & 2) != 0) {
            list2 = wallGetCommentExtendedResponse.profiles;
        }
        if ((i & 4) != 0) {
            list3 = wallGetCommentExtendedResponse.groups;
        }
        return wallGetCommentExtendedResponse.copy(list, list2, list3);
    }

    public final List<WallWallComment> component1() {
        return this.items;
    }

    public final List<UsersUser> component2() {
        return this.profiles;
    }

    public final List<GroupsGroup> component3() {
        return this.groups;
    }

    public final WallGetCommentExtendedResponse copy(List<WallWallComment> items, List<UsersUser> profiles, List<GroupsGroup> groups) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        Intrinsics.checkNotNullParameter(groups, "groups");
        return new WallGetCommentExtendedResponse(items, profiles, groups);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallGetCommentExtendedResponse)) {
            return false;
        }
        WallGetCommentExtendedResponse wallGetCommentExtendedResponse = (WallGetCommentExtendedResponse) other;
        return Intrinsics.areEqual(this.items, wallGetCommentExtendedResponse.items) && Intrinsics.areEqual(this.profiles, wallGetCommentExtendedResponse.profiles) && Intrinsics.areEqual(this.groups, wallGetCommentExtendedResponse.groups);
    }

    public int hashCode() {
        return (((this.items.hashCode() * 31) + this.profiles.hashCode()) * 31) + this.groups.hashCode();
    }

    public String toString() {
        return "WallGetCommentExtendedResponse(items=" + this.items + ", profiles=" + this.profiles + ", groups=" + this.groups + ')';
    }

    public WallGetCommentExtendedResponse(List<WallWallComment> items, List<UsersUser> profiles, List<GroupsGroup> groups) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        Intrinsics.checkNotNullParameter(groups, "groups");
        this.items = items;
        this.profiles = profiles;
        this.groups = groups;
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
}
