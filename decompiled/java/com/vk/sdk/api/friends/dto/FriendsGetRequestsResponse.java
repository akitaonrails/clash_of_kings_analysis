package com.vk.sdk.api.friends.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: FriendsGetRequestsResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B/\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0007J\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u0011\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ8\u0010\u0011\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0012J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0017\u001a\u00020\u0018HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\u000b\u0010\tR\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/friends/dto/FriendsGetRequestsResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "countUnread", "(Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCountUnread", "getItems", "()Ljava/util/List;", "component1", "component2", "component3", "copy", "(Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Integer;)Lcom/vk/sdk/api/friends/dto/FriendsGetRequestsResponse;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class FriendsGetRequestsResponse {

    @SerializedName("count")
    private final Integer count;

    @SerializedName("count_unread")
    private final Integer countUnread;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<Integer> items;

    public FriendsGetRequestsResponse() {
        this(null, null, null, 7, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ FriendsGetRequestsResponse copy$default(FriendsGetRequestsResponse friendsGetRequestsResponse, Integer num, List list, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = friendsGetRequestsResponse.count;
        }
        if ((i & 2) != 0) {
            list = friendsGetRequestsResponse.items;
        }
        if ((i & 4) != 0) {
            num2 = friendsGetRequestsResponse.countUnread;
        }
        return friendsGetRequestsResponse.copy(num, list, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    public final List<Integer> component2() {
        return this.items;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getCountUnread() {
        return this.countUnread;
    }

    public final FriendsGetRequestsResponse copy(Integer count, List<Integer> items, Integer countUnread) {
        return new FriendsGetRequestsResponse(count, items, countUnread);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof FriendsGetRequestsResponse)) {
            return false;
        }
        FriendsGetRequestsResponse friendsGetRequestsResponse = (FriendsGetRequestsResponse) other;
        return Intrinsics.areEqual(this.count, friendsGetRequestsResponse.count) && Intrinsics.areEqual(this.items, friendsGetRequestsResponse.items) && Intrinsics.areEqual(this.countUnread, friendsGetRequestsResponse.countUnread);
    }

    public int hashCode() {
        Integer num = this.count;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        List<Integer> list = this.items;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        Integer num2 = this.countUnread;
        return iHashCode2 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "FriendsGetRequestsResponse(count=" + this.count + ", items=" + this.items + ", countUnread=" + this.countUnread + ')';
    }

    public FriendsGetRequestsResponse(Integer num, List<Integer> list, Integer num2) {
        this.count = num;
        this.items = list;
        this.countUnread = num2;
    }

    public /* synthetic */ FriendsGetRequestsResponse(Integer num, List list, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : list, (i & 4) != 0 ? null : num2);
    }

    public final Integer getCount() {
        return this.count;
    }

    public final List<Integer> getItems() {
        return this.items;
    }

    public final Integer getCountUnread() {
        return this.countUnread;
    }
}
