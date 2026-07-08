package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketSearchExtendedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u0007\u0012\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007¢\u0006\u0002\u0010\nJ\t\u0010\u0012\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0005HÆ\u0003J\u000f\u0010\u0014\u001a\b\u0012\u0004\u0012\u00020\b0\u0007HÆ\u0003J\u0011\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0003J?\u0010\u0016\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\u000e\b\u0002\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u00072\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0017\u001a\u00020\u00182\b\u0010\u0019\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001a\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u001c\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u001e\u0010\t\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000eR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketSearchExtendedResponse;", "", "count", "", "viewType", "Lcom/vk/sdk/api/market/dto/MarketServicesViewType;", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/market/dto/MarketMarketItemFull;", "variants", "(ILcom/vk/sdk/api/market/dto/MarketServicesViewType;Ljava/util/List;Ljava/util/List;)V", "getCount", "()I", "getItems", "()Ljava/util/List;", "getVariants", "getViewType", "()Lcom/vk/sdk/api/market/dto/MarketServicesViewType;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketSearchExtendedResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<MarketMarketItemFull> items;

    @SerializedName("variants")
    private final List<MarketMarketItemFull> variants;

    @SerializedName("view_type")
    private final MarketServicesViewType viewType;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MarketSearchExtendedResponse copy$default(MarketSearchExtendedResponse marketSearchExtendedResponse, int i, MarketServicesViewType marketServicesViewType, List list, List list2, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = marketSearchExtendedResponse.count;
        }
        if ((i2 & 2) != 0) {
            marketServicesViewType = marketSearchExtendedResponse.viewType;
        }
        if ((i2 & 4) != 0) {
            list = marketSearchExtendedResponse.items;
        }
        if ((i2 & 8) != 0) {
            list2 = marketSearchExtendedResponse.variants;
        }
        return marketSearchExtendedResponse.copy(i, marketServicesViewType, list, list2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final MarketServicesViewType getViewType() {
        return this.viewType;
    }

    public final List<MarketMarketItemFull> component3() {
        return this.items;
    }

    public final List<MarketMarketItemFull> component4() {
        return this.variants;
    }

    public final MarketSearchExtendedResponse copy(int count, MarketServicesViewType viewType, List<MarketMarketItemFull> items, List<MarketMarketItemFull> variants) {
        Intrinsics.checkNotNullParameter(viewType, "viewType");
        Intrinsics.checkNotNullParameter(items, "items");
        return new MarketSearchExtendedResponse(count, viewType, items, variants);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketSearchExtendedResponse)) {
            return false;
        }
        MarketSearchExtendedResponse marketSearchExtendedResponse = (MarketSearchExtendedResponse) other;
        return this.count == marketSearchExtendedResponse.count && this.viewType == marketSearchExtendedResponse.viewType && Intrinsics.areEqual(this.items, marketSearchExtendedResponse.items) && Intrinsics.areEqual(this.variants, marketSearchExtendedResponse.variants);
    }

    public int hashCode() {
        int iHashCode = ((((this.count * 31) + this.viewType.hashCode()) * 31) + this.items.hashCode()) * 31;
        List<MarketMarketItemFull> list = this.variants;
        return iHashCode + (list == null ? 0 : list.hashCode());
    }

    public String toString() {
        return "MarketSearchExtendedResponse(count=" + this.count + ", viewType=" + this.viewType + ", items=" + this.items + ", variants=" + this.variants + ')';
    }

    public MarketSearchExtendedResponse(int i, MarketServicesViewType viewType, List<MarketMarketItemFull> items, List<MarketMarketItemFull> list) {
        Intrinsics.checkNotNullParameter(viewType, "viewType");
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.viewType = viewType;
        this.items = items;
        this.variants = list;
    }

    public /* synthetic */ MarketSearchExtendedResponse(int i, MarketServicesViewType marketServicesViewType, List list, List list2, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, marketServicesViewType, list, (i2 & 8) != 0 ? null : list2);
    }

    public final int getCount() {
        return this.count;
    }

    public final MarketServicesViewType getViewType() {
        return this.viewType;
    }

    public final List<MarketMarketItemFull> getItems() {
        return this.items;
    }

    public final List<MarketMarketItemFull> getVariants() {
        return this.variants;
    }
}
