package com.vk.sdk.api.stories.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesGetBannedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001b\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00030\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\f\u001a\b\u0012\u0004\u0012\u00020\u00030\u0005HÆ\u0003J#\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00030\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00030\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesGetBannedResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "(ILjava/util/List;)V", "getCount", "()I", "getItems", "()Ljava/util/List;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesGetBannedResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<Integer> items;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ StoriesGetBannedResponse copy$default(StoriesGetBannedResponse storiesGetBannedResponse, int i, List list, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = storiesGetBannedResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = storiesGetBannedResponse.items;
        }
        return storiesGetBannedResponse.copy(i, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<Integer> component2() {
        return this.items;
    }

    public final StoriesGetBannedResponse copy(int count, List<Integer> items) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new StoriesGetBannedResponse(count, items);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesGetBannedResponse)) {
            return false;
        }
        StoriesGetBannedResponse storiesGetBannedResponse = (StoriesGetBannedResponse) other;
        return this.count == storiesGetBannedResponse.count && Intrinsics.areEqual(this.items, storiesGetBannedResponse.items);
    }

    public int hashCode() {
        return (this.count * 31) + this.items.hashCode();
    }

    public String toString() {
        return "StoriesGetBannedResponse(count=" + this.count + ", items=" + this.items + ')';
    }

    public StoriesGetBannedResponse(int i, List<Integer> items) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
    }

    public final int getCount() {
        return this.count;
    }

    public final List<Integer> getItems() {
        return this.items;
    }
}
