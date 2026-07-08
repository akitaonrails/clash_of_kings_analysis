package com.vk.sdk.api.board.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.users.dto.UsersUserMin;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BoardGetTopicsExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000<\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B9\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\n\u0012\f\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\f0\u0005¢\u0006\u0002\u0010\rJ\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0018\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\t\u0010\u0019\u001a\u00020\bHÆ\u0003J\t\u0010\u001a\u001a\u00020\nHÆ\u0003J\u000f\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\f0\u0005HÆ\u0003JG\u0010\u001c\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\n2\u000e\b\u0002\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\f0\u0005HÆ\u0001J\u0013\u0010\u001d\u001a\u00020\u001e2\b\u0010\u001f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010 \u001a\u00020\u0003HÖ\u0001J\t\u0010!\u001a\u00020\"HÖ\u0001R\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u001c\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\f0\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0015¨\u0006#"}, d2 = {"Lcom/vk/sdk/api/board/dto/BoardGetTopicsExtendedResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/board/dto/BoardTopic;", "defaultOrder", "Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;", "canAddTopics", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "profiles", "Lcom/vk/sdk/api/users/dto/UsersUserMin;", "(ILjava/util/List;Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;)V", "getCanAddTopics", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCount", "()I", "getDefaultOrder", "()Lcom/vk/sdk/api/board/dto/BoardDefaultOrder;", "getItems", "()Ljava/util/List;", "getProfiles", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BoardGetTopicsExtendedResponse {

    @SerializedName("can_add_topics")
    private final BaseBoolInt canAddTopics;

    @SerializedName("count")
    private final int count;

    @SerializedName("default_order")
    private final BoardDefaultOrder defaultOrder;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<BoardTopic> items;

    @SerializedName("profiles")
    private final List<UsersUserMin> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ BoardGetTopicsExtendedResponse copy$default(BoardGetTopicsExtendedResponse boardGetTopicsExtendedResponse, int i, List list, BoardDefaultOrder boardDefaultOrder, BaseBoolInt baseBoolInt, List list2, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = boardGetTopicsExtendedResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = boardGetTopicsExtendedResponse.items;
        }
        List list3 = list;
        if ((i2 & 4) != 0) {
            boardDefaultOrder = boardGetTopicsExtendedResponse.defaultOrder;
        }
        BoardDefaultOrder boardDefaultOrder2 = boardDefaultOrder;
        if ((i2 & 8) != 0) {
            baseBoolInt = boardGetTopicsExtendedResponse.canAddTopics;
        }
        BaseBoolInt baseBoolInt2 = baseBoolInt;
        if ((i2 & 16) != 0) {
            list2 = boardGetTopicsExtendedResponse.profiles;
        }
        return boardGetTopicsExtendedResponse.copy(i, list3, boardDefaultOrder2, baseBoolInt2, list2);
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

    public final List<UsersUserMin> component5() {
        return this.profiles;
    }

    public final BoardGetTopicsExtendedResponse copy(int count, List<BoardTopic> items, BoardDefaultOrder defaultOrder, BaseBoolInt canAddTopics, List<UsersUserMin> profiles) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(defaultOrder, "defaultOrder");
        Intrinsics.checkNotNullParameter(canAddTopics, "canAddTopics");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        return new BoardGetTopicsExtendedResponse(count, items, defaultOrder, canAddTopics, profiles);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BoardGetTopicsExtendedResponse)) {
            return false;
        }
        BoardGetTopicsExtendedResponse boardGetTopicsExtendedResponse = (BoardGetTopicsExtendedResponse) other;
        return this.count == boardGetTopicsExtendedResponse.count && Intrinsics.areEqual(this.items, boardGetTopicsExtendedResponse.items) && this.defaultOrder == boardGetTopicsExtendedResponse.defaultOrder && this.canAddTopics == boardGetTopicsExtendedResponse.canAddTopics && Intrinsics.areEqual(this.profiles, boardGetTopicsExtendedResponse.profiles);
    }

    public int hashCode() {
        return (((((((this.count * 31) + this.items.hashCode()) * 31) + this.defaultOrder.hashCode()) * 31) + this.canAddTopics.hashCode()) * 31) + this.profiles.hashCode();
    }

    public String toString() {
        return "BoardGetTopicsExtendedResponse(count=" + this.count + ", items=" + this.items + ", defaultOrder=" + this.defaultOrder + ", canAddTopics=" + this.canAddTopics + ", profiles=" + this.profiles + ')';
    }

    public BoardGetTopicsExtendedResponse(int i, List<BoardTopic> items, BoardDefaultOrder defaultOrder, BaseBoolInt canAddTopics, List<UsersUserMin> profiles) {
        Intrinsics.checkNotNullParameter(items, "items");
        Intrinsics.checkNotNullParameter(defaultOrder, "defaultOrder");
        Intrinsics.checkNotNullParameter(canAddTopics, "canAddTopics");
        Intrinsics.checkNotNullParameter(profiles, "profiles");
        this.count = i;
        this.items = items;
        this.defaultOrder = defaultOrder;
        this.canAddTopics = canAddTopics;
        this.profiles = profiles;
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

    public final List<UsersUserMin> getProfiles() {
        return this.profiles;
    }
}
