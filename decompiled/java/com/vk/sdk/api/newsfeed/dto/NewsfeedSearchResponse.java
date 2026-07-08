package com.vk.sdk.api.newsfeed.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.wall.dto.WallWallpostFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewsfeedSearchResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0013\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BM\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u000bJ\u0011\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010\u0018\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u0019\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010\rJV\u0010\u001a\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\tHÖ\u0001J\t\u0010 \u001a\u00020\u0006HÖ\u0001R\u001a\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u001e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0010R\u001a\u0010\n\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0014\u0010\r¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedSearchResponse;", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/wall/dto/WallWallpostFull;", "suggestedQueries", "", "nextFrom", "count", "", "totalCount", "(Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getItems", "()Ljava/util/List;", "getNextFrom", "()Ljava/lang/String;", "getSuggestedQueries", "getTotalCount", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/newsfeed/dto/NewsfeedSearchResponse;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedSearchResponse {

    @SerializedName("count")
    private final Integer count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<WallWallpostFull> items;

    @SerializedName("next_from")
    private final String nextFrom;

    @SerializedName("suggested_queries")
    private final List<String> suggestedQueries;

    @SerializedName("total_count")
    private final Integer totalCount;

    public NewsfeedSearchResponse() {
        this(null, null, null, null, null, 31, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ NewsfeedSearchResponse copy$default(NewsfeedSearchResponse newsfeedSearchResponse, List list, List list2, String str, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = newsfeedSearchResponse.items;
        }
        if ((i & 2) != 0) {
            list2 = newsfeedSearchResponse.suggestedQueries;
        }
        List list3 = list2;
        if ((i & 4) != 0) {
            str = newsfeedSearchResponse.nextFrom;
        }
        String str2 = str;
        if ((i & 8) != 0) {
            num = newsfeedSearchResponse.count;
        }
        Integer num3 = num;
        if ((i & 16) != 0) {
            num2 = newsfeedSearchResponse.totalCount;
        }
        return newsfeedSearchResponse.copy(list, list3, str2, num3, num2);
    }

    public final List<WallWallpostFull> component1() {
        return this.items;
    }

    public final List<String> component2() {
        return this.suggestedQueries;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getNextFrom() {
        return this.nextFrom;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getTotalCount() {
        return this.totalCount;
    }

    public final NewsfeedSearchResponse copy(List<WallWallpostFull> items, List<String> suggestedQueries, String nextFrom, Integer count, Integer totalCount) {
        return new NewsfeedSearchResponse(items, suggestedQueries, nextFrom, count, totalCount);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedSearchResponse)) {
            return false;
        }
        NewsfeedSearchResponse newsfeedSearchResponse = (NewsfeedSearchResponse) other;
        return Intrinsics.areEqual(this.items, newsfeedSearchResponse.items) && Intrinsics.areEqual(this.suggestedQueries, newsfeedSearchResponse.suggestedQueries) && Intrinsics.areEqual(this.nextFrom, newsfeedSearchResponse.nextFrom) && Intrinsics.areEqual(this.count, newsfeedSearchResponse.count) && Intrinsics.areEqual(this.totalCount, newsfeedSearchResponse.totalCount);
    }

    public int hashCode() {
        List<WallWallpostFull> list = this.items;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        List<String> list2 = this.suggestedQueries;
        int iHashCode2 = (iHashCode + (list2 == null ? 0 : list2.hashCode())) * 31;
        String str = this.nextFrom;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.count;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.totalCount;
        return iHashCode4 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "NewsfeedSearchResponse(items=" + this.items + ", suggestedQueries=" + this.suggestedQueries + ", nextFrom=" + this.nextFrom + ", count=" + this.count + ", totalCount=" + this.totalCount + ')';
    }

    public NewsfeedSearchResponse(List<WallWallpostFull> list, List<String> list2, String str, Integer num, Integer num2) {
        this.items = list;
        this.suggestedQueries = list2;
        this.nextFrom = str;
        this.count = num;
        this.totalCount = num2;
    }

    public /* synthetic */ NewsfeedSearchResponse(List list, List list2, String str, Integer num, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : list2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : num2);
    }

    public final List<WallWallpostFull> getItems() {
        return this.items;
    }

    public final List<String> getSuggestedQueries() {
        return this.suggestedQueries;
    }

    public final String getNextFrom() {
        return this.nextFrom;
    }

    public final Integer getCount() {
        return this.count;
    }

    public final Integer getTotalCount() {
        return this.totalCount;
    }
}
