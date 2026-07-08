package com.vk.sdk.api.orders.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: OrdersAmount.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B#\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\u0007J\u0011\u0010\f\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\r\u001a\u0004\u0018\u00010\u0006HÆ\u0003J'\u0010\u000e\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0006HÖ\u0001R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/orders/dto/OrdersAmount;", "", "amounts", "", "Lcom/vk/sdk/api/orders/dto/OrdersAmountItem;", FirebaseAnalytics.Param.CURRENCY, "", "(Ljava/util/List;Ljava/lang/String;)V", "getAmounts", "()Ljava/util/List;", "getCurrency", "()Ljava/lang/String;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class OrdersAmount {

    @SerializedName("amounts")
    private final List<OrdersAmountItem> amounts;

    @SerializedName(FirebaseAnalytics.Param.CURRENCY)
    private final String currency;

    /* JADX WARN: Multi-variable type inference failed */
    public OrdersAmount() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ OrdersAmount copy$default(OrdersAmount ordersAmount, List list, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            list = ordersAmount.amounts;
        }
        if ((i & 2) != 0) {
            str = ordersAmount.currency;
        }
        return ordersAmount.copy(list, str);
    }

    public final List<OrdersAmountItem> component1() {
        return this.amounts;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getCurrency() {
        return this.currency;
    }

    public final OrdersAmount copy(List<OrdersAmountItem> amounts, String currency) {
        return new OrdersAmount(amounts, currency);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof OrdersAmount)) {
            return false;
        }
        OrdersAmount ordersAmount = (OrdersAmount) other;
        return Intrinsics.areEqual(this.amounts, ordersAmount.amounts) && Intrinsics.areEqual(this.currency, ordersAmount.currency);
    }

    public int hashCode() {
        List<OrdersAmountItem> list = this.amounts;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        String str = this.currency;
        return iHashCode + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "OrdersAmount(amounts=" + this.amounts + ", currency=" + this.currency + ')';
    }

    public OrdersAmount(List<OrdersAmountItem> list, String str) {
        this.amounts = list;
        this.currency = str;
    }

    public /* synthetic */ OrdersAmount(List list, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : str);
    }

    public final List<OrdersAmountItem> getAmounts() {
        return this.amounts;
    }

    public final String getCurrency() {
        return this.currency;
    }
}
