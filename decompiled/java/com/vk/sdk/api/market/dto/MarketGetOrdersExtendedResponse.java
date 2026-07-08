package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroupFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketGetOrdersExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B-\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0005¢\u0006\u0002\u0010\tJ\t\u0010\u000f\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0010\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\u0011\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0005HÆ\u0003J5\u0010\u0012\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0017\u001a\u00020\u0018HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\r¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketGetOrdersExtendedResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/market/dto/MarketOrder;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFull;", "(ILjava/util/List;Ljava/util/List;)V", "getCount", "()I", "getGroups", "()Ljava/util/List;", "getItems", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketGetOrdersExtendedResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName("groups")
    private final List<GroupsGroupFull> groups;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<MarketOrder> items;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MarketGetOrdersExtendedResponse copy$default(MarketGetOrdersExtendedResponse marketGetOrdersExtendedResponse, int i, List list, List list2, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = marketGetOrdersExtendedResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = marketGetOrdersExtendedResponse.items;
        }
        if ((i2 & 4) != 0) {
            list2 = marketGetOrdersExtendedResponse.groups;
        }
        return marketGetOrdersExtendedResponse.copy(i, list, list2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<MarketOrder> component2() {
        return this.items;
    }

    public final List<GroupsGroupFull> component3() {
        return this.groups;
    }

    public final MarketGetOrdersExtendedResponse copy(int count, List<MarketOrder> items, List<GroupsGroupFull> groups) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new MarketGetOrdersExtendedResponse(count, items, groups);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketGetOrdersExtendedResponse)) {
            return false;
        }
        MarketGetOrdersExtendedResponse marketGetOrdersExtendedResponse = (MarketGetOrdersExtendedResponse) other;
        return this.count == marketGetOrdersExtendedResponse.count && Intrinsics.areEqual(this.items, marketGetOrdersExtendedResponse.items) && Intrinsics.areEqual(this.groups, marketGetOrdersExtendedResponse.groups);
    }

    public int hashCode() {
        int iHashCode = ((this.count * 31) + this.items.hashCode()) * 31;
        List<GroupsGroupFull> list = this.groups;
        return iHashCode + (list == null ? 0 : list.hashCode());
    }

    public String toString() {
        return "MarketGetOrdersExtendedResponse(count=" + this.count + ", items=" + this.items + ", groups=" + this.groups + ')';
    }

    public MarketGetOrdersExtendedResponse(int i, List<MarketOrder> items, List<GroupsGroupFull> list) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
        this.groups = list;
    }

    public /* synthetic */ MarketGetOrdersExtendedResponse(int i, List list, List list2, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, list, (i2 & 4) != 0 ? null : list2);
    }

    public final int getCount() {
        return this.count;
    }

    public final List<MarketOrder> getItems() {
        return this.items;
    }

    public final List<GroupsGroupFull> getGroups() {
        return this.groups;
    }
}
