package com.vk.sdk.api.stories.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesGetViewersExtendedV5115Response.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\f\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B'\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\tJ\t\u0010\u0010\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0011\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\u000b\u0010\u0012\u001a\u0004\u0018\u00010\bHÆ\u0003J/\u0010\u0013\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\bHÆ\u0001J\u0013\u0010\u0014\u001a\u00020\u00152\b\u0010\u0016\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0018\u001a\u00020\bHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000f¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesGetViewersExtendedV5115Response;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/stories/dto/StoriesViewersItem;", "hiddenReason", "", "(ILjava/util/List;Ljava/lang/String;)V", "getCount", "()I", "getHiddenReason", "()Ljava/lang/String;", "getItems", "()Ljava/util/List;", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesGetViewersExtendedV5115Response {

    @SerializedName("count")
    private final int count;

    @SerializedName("hidden_reason")
    private final String hiddenReason;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<StoriesViewersItem> items;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ StoriesGetViewersExtendedV5115Response copy$default(StoriesGetViewersExtendedV5115Response storiesGetViewersExtendedV5115Response, int i, List list, String str, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = storiesGetViewersExtendedV5115Response.count;
        }
        if ((i2 & 2) != 0) {
            list = storiesGetViewersExtendedV5115Response.items;
        }
        if ((i2 & 4) != 0) {
            str = storiesGetViewersExtendedV5115Response.hiddenReason;
        }
        return storiesGetViewersExtendedV5115Response.copy(i, list, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<StoriesViewersItem> component2() {
        return this.items;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getHiddenReason() {
        return this.hiddenReason;
    }

    public final StoriesGetViewersExtendedV5115Response copy(int count, List<StoriesViewersItem> items, String hiddenReason) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new StoriesGetViewersExtendedV5115Response(count, items, hiddenReason);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesGetViewersExtendedV5115Response)) {
            return false;
        }
        StoriesGetViewersExtendedV5115Response storiesGetViewersExtendedV5115Response = (StoriesGetViewersExtendedV5115Response) other;
        return this.count == storiesGetViewersExtendedV5115Response.count && Intrinsics.areEqual(this.items, storiesGetViewersExtendedV5115Response.items) && Intrinsics.areEqual(this.hiddenReason, storiesGetViewersExtendedV5115Response.hiddenReason);
    }

    public int hashCode() {
        int iHashCode = ((this.count * 31) + this.items.hashCode()) * 31;
        String str = this.hiddenReason;
        return iHashCode + (str == null ? 0 : str.hashCode());
    }

    public String toString() {
        return "StoriesGetViewersExtendedV5115Response(count=" + this.count + ", items=" + this.items + ", hiddenReason=" + this.hiddenReason + ')';
    }

    public StoriesGetViewersExtendedV5115Response(int i, List<StoriesViewersItem> items, String str) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
        this.hiddenReason = str;
    }

    public /* synthetic */ StoriesGetViewersExtendedV5115Response(int i, List list, String str, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, list, (i2 & 4) != 0 ? null : str);
    }

    public final int getCount() {
        return this.count;
    }

    public final List<StoriesViewersItem> getItems() {
        return this.items;
    }

    public final String getHiddenReason() {
        return this.hiddenReason;
    }
}
