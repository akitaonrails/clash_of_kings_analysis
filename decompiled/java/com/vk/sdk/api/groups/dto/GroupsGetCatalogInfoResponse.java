package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsGetCatalogInfoResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001f\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\t\u0010\f\u001a\u00020\u0003HÆ\u0003J\u0011\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J%\u0010\u000e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsGetCatalogInfoResponse;", "", "enabled", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "categories", "", "Lcom/vk/sdk/api/groups/dto/GroupsGroupCategory;", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;)V", "getCategories", "()Ljava/util/List;", "getEnabled", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsGetCatalogInfoResponse {

    @SerializedName("categories")
    private final List<GroupsGroupCategory> categories;

    @SerializedName("enabled")
    private final BaseBoolInt enabled;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ GroupsGetCatalogInfoResponse copy$default(GroupsGetCatalogInfoResponse groupsGetCatalogInfoResponse, BaseBoolInt baseBoolInt, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = groupsGetCatalogInfoResponse.enabled;
        }
        if ((i & 2) != 0) {
            list = groupsGetCatalogInfoResponse.categories;
        }
        return groupsGetCatalogInfoResponse.copy(baseBoolInt, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getEnabled() {
        return this.enabled;
    }

    public final List<GroupsGroupCategory> component2() {
        return this.categories;
    }

    public final GroupsGetCatalogInfoResponse copy(BaseBoolInt enabled, List<GroupsGroupCategory> categories) {
        Intrinsics.checkNotNullParameter(enabled, "enabled");
        return new GroupsGetCatalogInfoResponse(enabled, categories);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsGetCatalogInfoResponse)) {
            return false;
        }
        GroupsGetCatalogInfoResponse groupsGetCatalogInfoResponse = (GroupsGetCatalogInfoResponse) other;
        return this.enabled == groupsGetCatalogInfoResponse.enabled && Intrinsics.areEqual(this.categories, groupsGetCatalogInfoResponse.categories);
    }

    public int hashCode() {
        int iHashCode = this.enabled.hashCode() * 31;
        List<GroupsGroupCategory> list = this.categories;
        return iHashCode + (list == null ? 0 : list.hashCode());
    }

    public String toString() {
        return "GroupsGetCatalogInfoResponse(enabled=" + this.enabled + ", categories=" + this.categories + ')';
    }

    public GroupsGetCatalogInfoResponse(BaseBoolInt enabled, List<GroupsGroupCategory> list) {
        Intrinsics.checkNotNullParameter(enabled, "enabled");
        this.enabled = enabled;
        this.categories = list;
    }

    public /* synthetic */ GroupsGetCatalogInfoResponse(BaseBoolInt baseBoolInt, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(baseBoolInt, (i & 2) != 0 ? null : list);
    }

    public final BaseBoolInt getEnabled() {
        return this.enabled;
    }

    public final List<GroupsGroupCategory> getCategories() {
        return this.categories;
    }
}
