package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketPrice.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0016\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000bJ\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0018\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0019\u001a\u0004\u0018\u00010\bHÆ\u0003¢\u0006\u0002\u0010\u0011J\u000b\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u001b\u001a\u0004\u0018\u00010\u0003HÆ\u0003JP\u0010\u001c\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u001dJ\u0013\u0010\u001e\u001a\u00020\u001f2\b\u0010 \u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010!\u001a\u00020\bHÖ\u0001J\t\u0010\"\u001a\u00020\u0003HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0010\u0010\u0011R\u0018\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\rR\u0018\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\rR\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\r¨\u0006#"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketPrice;", "", "amount", "", FirebaseAnalytics.Param.CURRENCY, "Lcom/vk/sdk/api/market/dto/MarketCurrency;", "text", "discountRate", "", "oldAmount", "oldAmountText", "(Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketCurrency;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;)V", "getAmount", "()Ljava/lang/String;", "getCurrency", "()Lcom/vk/sdk/api/market/dto/MarketCurrency;", "getDiscountRate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getOldAmount", "getOldAmountText", "getText", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketCurrency;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/sdk/api/market/dto/MarketPrice;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketPrice {

    @SerializedName("amount")
    private final String amount;

    @SerializedName(FirebaseAnalytics.Param.CURRENCY)
    private final MarketCurrency currency;

    @SerializedName("discount_rate")
    private final Integer discountRate;

    @SerializedName("old_amount")
    private final String oldAmount;

    @SerializedName("old_amount_text")
    private final String oldAmountText;

    @SerializedName("text")
    private final String text;

    public static /* synthetic */ MarketPrice copy$default(MarketPrice marketPrice, String str, MarketCurrency marketCurrency, String str2, Integer num, String str3, String str4, int i, Object obj) {
        if ((i & 1) != 0) {
            str = marketPrice.amount;
        }
        if ((i & 2) != 0) {
            marketCurrency = marketPrice.currency;
        }
        MarketCurrency marketCurrency2 = marketCurrency;
        if ((i & 4) != 0) {
            str2 = marketPrice.text;
        }
        String str5 = str2;
        if ((i & 8) != 0) {
            num = marketPrice.discountRate;
        }
        Integer num2 = num;
        if ((i & 16) != 0) {
            str3 = marketPrice.oldAmount;
        }
        String str6 = str3;
        if ((i & 32) != 0) {
            str4 = marketPrice.oldAmountText;
        }
        return marketPrice.copy(str, marketCurrency2, str5, num2, str6, str4);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getAmount() {
        return this.amount;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final MarketCurrency getCurrency() {
        return this.currency;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getText() {
        return this.text;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getDiscountRate() {
        return this.discountRate;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getOldAmount() {
        return this.oldAmount;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getOldAmountText() {
        return this.oldAmountText;
    }

    public final MarketPrice copy(String amount, MarketCurrency currency, String text, Integer discountRate, String oldAmount, String oldAmountText) {
        Intrinsics.checkNotNullParameter(amount, "amount");
        Intrinsics.checkNotNullParameter(currency, "currency");
        Intrinsics.checkNotNullParameter(text, "text");
        return new MarketPrice(amount, currency, text, discountRate, oldAmount, oldAmountText);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketPrice)) {
            return false;
        }
        MarketPrice marketPrice = (MarketPrice) other;
        return Intrinsics.areEqual(this.amount, marketPrice.amount) && Intrinsics.areEqual(this.currency, marketPrice.currency) && Intrinsics.areEqual(this.text, marketPrice.text) && Intrinsics.areEqual(this.discountRate, marketPrice.discountRate) && Intrinsics.areEqual(this.oldAmount, marketPrice.oldAmount) && Intrinsics.areEqual(this.oldAmountText, marketPrice.oldAmountText);
    }

    public int hashCode() {
        int iHashCode = ((((this.amount.hashCode() * 31) + this.currency.hashCode()) * 31) + this.text.hashCode()) * 31;
        Integer num = this.discountRate;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        String str = this.oldAmount;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.oldAmountText;
        return iHashCode3 + (str2 != null ? str2.hashCode() : 0);
    }

    public String toString() {
        return "MarketPrice(amount=" + this.amount + ", currency=" + this.currency + ", text=" + this.text + ", discountRate=" + this.discountRate + ", oldAmount=" + this.oldAmount + ", oldAmountText=" + this.oldAmountText + ')';
    }

    public MarketPrice(String amount, MarketCurrency currency, String text, Integer num, String str, String str2) {
        Intrinsics.checkNotNullParameter(amount, "amount");
        Intrinsics.checkNotNullParameter(currency, "currency");
        Intrinsics.checkNotNullParameter(text, "text");
        this.amount = amount;
        this.currency = currency;
        this.text = text;
        this.discountRate = num;
        this.oldAmount = str;
        this.oldAmountText = str2;
    }

    public /* synthetic */ MarketPrice(String str, MarketCurrency marketCurrency, String str2, Integer num, String str3, String str4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, marketCurrency, str2, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : str3, (i & 32) != 0 ? null : str4);
    }

    public final String getAmount() {
        return this.amount;
    }

    public final MarketCurrency getCurrency() {
        return this.currency;
    }

    public final String getText() {
        return this.text;
    }

    public final Integer getDiscountRate() {
        return this.discountRate;
    }

    public final String getOldAmount() {
        return this.oldAmount;
    }

    public final String getOldAmountText() {
        return this.oldAmountText;
    }
}
