package com.vk.sdk.api.stories.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesStoryStatsStat.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0019\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\f\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\bJ$\u0010\u000e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0005HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;", "", "state", "Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsState;", "count", "", "(Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsState;Ljava/lang/Integer;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getState", "()Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsState;", "component1", "component2", "copy", "(Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsState;Ljava/lang/Integer;)Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesStoryStatsStat {

    @SerializedName("count")
    private final Integer count;

    @SerializedName("state")
    private final StoriesStoryStatsState state;

    public static /* synthetic */ StoriesStoryStatsStat copy$default(StoriesStoryStatsStat storiesStoryStatsStat, StoriesStoryStatsState storiesStoryStatsState, Integer num, int i, Object obj) {
        if ((i & 1) != 0) {
            storiesStoryStatsState = storiesStoryStatsStat.state;
        }
        if ((i & 2) != 0) {
            num = storiesStoryStatsStat.count;
        }
        return storiesStoryStatsStat.copy(storiesStoryStatsState, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final StoriesStoryStatsState getState() {
        return this.state;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    public final StoriesStoryStatsStat copy(StoriesStoryStatsState state, Integer count) {
        Intrinsics.checkNotNullParameter(state, "state");
        return new StoriesStoryStatsStat(state, count);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesStoryStatsStat)) {
            return false;
        }
        StoriesStoryStatsStat storiesStoryStatsStat = (StoriesStoryStatsStat) other;
        return this.state == storiesStoryStatsStat.state && Intrinsics.areEqual(this.count, storiesStoryStatsStat.count);
    }

    public int hashCode() {
        int iHashCode = this.state.hashCode() * 31;
        Integer num = this.count;
        return iHashCode + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "StoriesStoryStatsStat(state=" + this.state + ", count=" + this.count + ')';
    }

    public StoriesStoryStatsStat(StoriesStoryStatsState state, Integer num) {
        Intrinsics.checkNotNullParameter(state, "state");
        this.state = state;
        this.count = num;
    }

    public /* synthetic */ StoriesStoryStatsStat(StoriesStoryStatsState storiesStoryStatsState, Integer num, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(storiesStoryStatsState, (i & 2) != 0 ? null : num);
    }

    public final StoriesStoryStatsState getState() {
        return this.state;
    }

    public final Integer getCount() {
        return this.count;
    }
}
