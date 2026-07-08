package com.vk.sdk.api.users.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersGetSubscriptionsExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001b\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005¢\u0006\u0002\u0010\u0007J\t\u0010\f\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\r\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J#\u0010\u000e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersGetSubscriptionsExtendedResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/users/dto/UsersSubscriptionsItem;", "(ILjava/util/List;)V", "getCount", "()I", "getItems", "()Ljava/util/List;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersGetSubscriptionsExtendedResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<UsersSubscriptionsItem> items;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ UsersGetSubscriptionsExtendedResponse copy$default(UsersGetSubscriptionsExtendedResponse usersGetSubscriptionsExtendedResponse, int i, List list, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = usersGetSubscriptionsExtendedResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = usersGetSubscriptionsExtendedResponse.items;
        }
        return usersGetSubscriptionsExtendedResponse.copy(i, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<UsersSubscriptionsItem> component2() {
        return this.items;
    }

    public final UsersGetSubscriptionsExtendedResponse copy(int count, List<? extends UsersSubscriptionsItem> items) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new UsersGetSubscriptionsExtendedResponse(count, items);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersGetSubscriptionsExtendedResponse)) {
            return false;
        }
        UsersGetSubscriptionsExtendedResponse usersGetSubscriptionsExtendedResponse = (UsersGetSubscriptionsExtendedResponse) other;
        return this.count == usersGetSubscriptionsExtendedResponse.count && Intrinsics.areEqual(this.items, usersGetSubscriptionsExtendedResponse.items);
    }

    public int hashCode() {
        return (this.count * 31) + this.items.hashCode();
    }

    public String toString() {
        return "UsersGetSubscriptionsExtendedResponse(count=" + this.count + ", items=" + this.items + ')';
    }

    /* JADX WARN: Multi-variable type inference failed */
    public UsersGetSubscriptionsExtendedResponse(int i, List<? extends UsersSubscriptionsItem> items) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
    }

    public final int getCount() {
        return this.count;
    }

    public final List<UsersSubscriptionsItem> getItems() {
        return this.items;
    }
}
