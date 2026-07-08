package com.vk.sdk.api.market.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketGetOrderByIdResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0011\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0004J\u000b\u0010\u0007\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0015\u0010\b\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\f\u001a\u00020\rHÖ\u0001J\t\u0010\u000e\u001a\u00020\u000fHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u0010"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketGetOrderByIdResponse;", "", "order", "Lcom/vk/sdk/api/market/dto/MarketOrder;", "(Lcom/vk/sdk/api/market/dto/MarketOrder;)V", "getOrder", "()Lcom/vk/sdk/api/market/dto/MarketOrder;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketGetOrderByIdResponse {

    @SerializedName("order")
    private final MarketOrder order;

    /* JADX WARN: Multi-variable type inference failed */
    public MarketGetOrderByIdResponse() {
        this(null, 1, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ MarketGetOrderByIdResponse copy$default(MarketGetOrderByIdResponse marketGetOrderByIdResponse, MarketOrder marketOrder, int i, Object obj) {
        if ((i & 1) != 0) {
            marketOrder = marketGetOrderByIdResponse.order;
        }
        return marketGetOrderByIdResponse.copy(marketOrder);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MarketOrder getOrder() {
        return this.order;
    }

    public final MarketGetOrderByIdResponse copy(MarketOrder order) {
        return new MarketGetOrderByIdResponse(order);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof MarketGetOrderByIdResponse) && Intrinsics.areEqual(this.order, ((MarketGetOrderByIdResponse) other).order);
    }

    public int hashCode() {
        MarketOrder marketOrder = this.order;
        if (marketOrder == null) {
            return 0;
        }
        return marketOrder.hashCode();
    }

    public String toString() {
        return "MarketGetOrderByIdResponse(order=" + this.order + ')';
    }

    public MarketGetOrderByIdResponse(MarketOrder marketOrder) {
        this.order = marketOrder;
    }

    public /* synthetic */ MarketGetOrderByIdResponse(MarketOrder marketOrder, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : marketOrder);
    }

    public final MarketOrder getOrder() {
        return this.order;
    }
}
