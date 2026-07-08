package com.vk.sdk.api.board.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BoardGetTopicsResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B+\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\n¢\u0006\u0002\u0010\u000bJ\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0015\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\t\u0010\u0016\u001a\u00020\bHÆ\u0003J\t\u0010\u0017\u001a\u00020\nHÆ\u0003J7\u0010\u0018\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\nHÆ\u0001J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001d\u001a\u00020\u001eHÖ\u0001R\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013¨\u0006\u001f"}, d2 = {"Lcom/vk/sdk/api/board/dto/BoardGetTopicsResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/board/dto/BoardTopic;", "defaultOrder", "Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;", "canAddTopics", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "(ILjava/util/List;Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "getCanAddTopics", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCount", "()I", "getDefaultOrder", "()Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;", "getItems", "()Ljava/util/List;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BoardGetTopicsResponse {

    @SerializedName("can_add_topics")
    private final BaseBoolInt canAddTopics;

    @SerializedName("count")
    private final int count;

    @SerializedName("default_order")
    private final BoardDefaultOrder defaultOrder;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<BoardTopic> items;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ BoardGetTopicsResponse copy$default(BoardGetTopicsResponse boardGetTopicsResponse, int i, List list, BoardDefaultOrder boardDefaultOrder, BaseBoolInt baseBoolInt, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = boardGetTopicsResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = boardGetTopicsResponse.items;
        }
        if ((i2 & 4) != 0) {
            boardDefaultOrder = boardGetTopicsResponse.defaultOrder;
        }
        if ((i2 & 8) != 0) {
            baseBoolInt = boardGetTopicsResponse.canAddTopics;
        }
        return boardGetTopicsResponse.copy(i, list, boardDefaultOrder, baseBoolInt);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<BoardTopic> component2() {
        return this.items;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BoardDefaultOrder getDefaultOrder() {
        return this.defaultOrder;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseBoolInt getCanAddTopics() {
        return this.canAddTopics;
    }

    public final BoardGetTopicsResponse copy(int count, List<BoardTopic> items, BoardDefaultOrder defaultOrder, BaseBoolInt canAddTopics) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(defaultOrder, "defaultOrder");
        Intrinsics.checkNotNullParameter(canAddTopics, "canAddTopics");
        return new BoardGetTopicsResponse(count, items, defaultOrder, canAddTopics);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BoardGetTopicsResponse)) {
            return false;
        }
        BoardGetTopicsResponse boardGetTopicsResponse = (BoardGetTopicsResponse) other;
        return this.count == boardGetTopicsResponse.count && Intrinsics.areEqual(this.items, boardGetTopicsResponse.items) && this.defaultOrder == boardGetTopicsResponse.defaultOrder && this.canAddTopics == boardGetTopicsResponse.canAddTopics;
    }

    public int hashCode() {
        return (((((this.count * 31) + this.items.hashCode()) * 31) + this.defaultOrder.hashCode()) * 31) + this.canAddTopics.hashCode();
    }

    public String toString() {
        return "BoardGetTopicsResponse(count=" + this.count + ", items=" + this.items + ", defaultOrder=" + this.defaultOrder + ", canAddTopics=" + this.canAddTopics + ')';
    }

    public BoardGetTopicsResponse(int i, List<BoardTopic> items, BoardDefaultOrder defaultOrder, BaseBoolInt canAddTopics) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(defaultOrder, "defaultOrder");
        Intrinsics.checkNotNullParameter(canAddTopics, "canAddTopics");
        this.count = i;
        this.items = items;
        this.defaultOrder = defaultOrder;
        this.canAddTopics = canAddTopics;
    }

    public final int getCount() {
        return this.count;
    }

    public final List<BoardTopic> getItems() {
        return this.items;
    }

    public final BoardDefaultOrder getDefaultOrder() {
        return this.defaultOrder;
    }

    public final BaseBoolInt getCanAddTopics() {
        return this.canAddTopics;
    }
}
