package com.vk.sdk.api.newsfeed.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.users.dto.UsersSubscriptionsItem;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewsfeedGetSuggestedSourcesResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B#\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u0010\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u0011\u0010\u000e\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J,\u0010\u000f\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0010J\u0013\u0010\u0011\u001a\u00020\u00122\b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\f¨\u0006\u0017"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetSuggestedSourcesResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/users/dto/UsersSubscriptionsItem;", "(Ljava/lang/Integer;Ljava/util/List;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getItems", "()Ljava/util/List;", "component1", "component2", "copy", "(Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetSuggestedSourcesResponse;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedGetSuggestedSourcesResponse {

    @SerializedName("count")
    private final Integer count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<UsersSubscriptionsItem> items;

    /* JADX WARN: Multi-variable type inference failed */
    public NewsfeedGetSuggestedSourcesResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ NewsfeedGetSuggestedSourcesResponse copy$default(NewsfeedGetSuggestedSourcesResponse newsfeedGetSuggestedSourcesResponse, Integer num, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            num = newsfeedGetSuggestedSourcesResponse.count;
        }
        if ((i & 2) != 0) {
            list = newsfeedGetSuggestedSourcesResponse.items;
        }
        return newsfeedGetSuggestedSourcesResponse.copy(num, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    public final List<UsersSubscriptionsItem> component2() {
        return this.items;
    }

    public final NewsfeedGetSuggestedSourcesResponse copy(Integer count, List<? extends UsersSubscriptionsItem> items) {
        return new NewsfeedGetSuggestedSourcesResponse(count, items);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedGetSuggestedSourcesResponse)) {
            return false;
        }
        NewsfeedGetSuggestedSourcesResponse newsfeedGetSuggestedSourcesResponse = (NewsfeedGetSuggestedSourcesResponse) other;
        return Intrinsics.areEqual(this.count, newsfeedGetSuggestedSourcesResponse.count) && Intrinsics.areEqual(this.items, newsfeedGetSuggestedSourcesResponse.items);
    }

    public int hashCode() {
        Integer num = this.count;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        List<UsersSubscriptionsItem> list = this.items;
        return iHashCode + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "NewsfeedGetSuggestedSourcesResponse(count=" + this.count + ", items=" + this.items + ')';
    }

    /* JADX WARN: Multi-variable type inference failed */
    public NewsfeedGetSuggestedSourcesResponse(Integer num, List<? extends UsersSubscriptionsItem> list) {
        this.count = num;
        this.items = list;
    }

    public /* synthetic */ NewsfeedGetSuggestedSourcesResponse(Integer num, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : list);
    }

    public final Integer getCount() {
        return this.count;
    }

    public final List<UsersSubscriptionsItem> getItems() {
        return this.items;
    }
}
