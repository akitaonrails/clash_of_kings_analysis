package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.google.firebase.analytics.FirebaseAnalytics;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: compiled from: SkuDetailsV2.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007¢\u0006\u0002\u0010\bJ\t\u0010\u000f\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0010\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0007HÆ\u0003J3\u0010\u0013\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u0007HÆ\u0001J\u0013\u0010\u0014\u001a\u00020\u00152\b\u0010\u0016\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0017\u001a\u00020\u0018HÖ\u0001J\u0010\u0010\u0019\u001a\u00020\u001a2\b\b\u0002\u0010\u001b\u001a\u00020\u0003J\u0006\u0010\u001c\u001a\u00020\u0003J\t\u0010\u001d\u001a\u00020\u0003HÖ\u0001R\u0013\u0010\u0005\u001a\u0004\u0018\u00010\u0003¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0011\u0010\u0006\u001a\u00020\u0007¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\nR\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\n¨\u0006\u001e"}, d2 = {"Lcom/appcoins/sdk/billing/SkuDetailsV2;", "", "sku", "", "title", "description", FirebaseAnalytics.Param.PRICE, "Lcom/appcoins/sdk/billing/PriceV2;", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/appcoins/sdk/billing/PriceV2;)V", "getDescription", "()Ljava/lang/String;", "getPrice", "()Lcom/appcoins/sdk/billing/PriceV2;", "getSku", "getTitle", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toSkuDetails", "Lcom/appcoins/sdk/billing/SkuDetails;", "type", "toSkuDetailsResponseString", "toString", "appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class SkuDetailsV2 {
    private final String description;
    private final PriceV2 price;
    private final String sku;
    private final String title;

    public static /* synthetic */ SkuDetailsV2 copy$default(SkuDetailsV2 skuDetailsV2, String str, String str2, String str3, PriceV2 priceV2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = skuDetailsV2.sku;
        }
        if ((i & 2) != 0) {
            str2 = skuDetailsV2.title;
        }
        if ((i & 4) != 0) {
            str3 = skuDetailsV2.description;
        }
        if ((i & 8) != 0) {
            priceV2 = skuDetailsV2.price;
        }
        return skuDetailsV2.copy(str, str2, str3, priceV2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getSku() {
        return this.sku;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final PriceV2 getPrice() {
        return this.price;
    }

    public final SkuDetailsV2 copy(String sku, String title, String description, PriceV2 price) {
        Intrinsics.checkNotNullParameter(sku, "sku");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(price, "price");
        return new SkuDetailsV2(sku, title, description, price);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof SkuDetailsV2)) {
            return false;
        }
        SkuDetailsV2 skuDetailsV2 = (SkuDetailsV2) other;
        return Intrinsics.areEqual(this.sku, skuDetailsV2.sku) && Intrinsics.areEqual(this.title, skuDetailsV2.title) && Intrinsics.areEqual(this.description, skuDetailsV2.description) && Intrinsics.areEqual(this.price, skuDetailsV2.price);
    }

    public int hashCode() {
        int iHashCode = ((this.sku.hashCode() * 31) + this.title.hashCode()) * 31;
        String str = this.description;
        return ((iHashCode + (str == null ? 0 : str.hashCode())) * 31) + this.price.hashCode();
    }

    public String toString() {
        return "SkuDetailsV2(sku=" + this.sku + ", title=" + this.title + ", description=" + ((Object) this.description) + ", price=" + this.price + ')';
    }

    public SkuDetailsV2(String sku, String title, String str, PriceV2 price) {
        Intrinsics.checkNotNullParameter(sku, "sku");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(price, "price");
        this.sku = sku;
        this.title = title;
        this.description = str;
        this.price = price;
    }

    public /* synthetic */ SkuDetailsV2(String str, String str2, String str3, PriceV2 priceV2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, str2, (i & 4) != 0 ? null : str3, priceV2);
    }

    public final String getSku() {
        return this.sku;
    }

    public final String getTitle() {
        return this.title;
    }

    public final String getDescription() {
        return this.description;
    }

    public final PriceV2 getPrice() {
        return this.price;
    }

    public static /* synthetic */ SkuDetails toSkuDetails$default(SkuDetailsV2 skuDetailsV2, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            str = "INAPP";
        }
        return skuDetailsV2.toSkuDetails(str);
    }

    public final SkuDetails toSkuDetails(String type) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new SkuDetails(type, this.sku, type, this.price.getLabel(), (long) this.price.getMicros(), this.price.getCurrency(), this.price.getAppc().getLabel(), (long) this.price.getAppc().getMicros(), "APPC", this.price.getLabel(), (long) this.price.getMicros(), this.price.getCurrency(), this.title, this.description);
    }

    public final String toSkuDetailsResponseString() throws JSONException {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put(PurchaseData.PRODUCT_ID, getSku());
        jSONObject.put("type", "INAPP");
        jSONObject.put(FirebaseAnalytics.Param.PRICE, getPrice().getLabel());
        jSONObject.put("price_currency_code", getPrice().getCurrency());
        jSONObject.put("price_amount_micros", getPrice().getMicros());
        jSONObject.put("appc_price", getPrice().getAppc().getLabel());
        jSONObject.put("appc_price_currency_code", "APPC");
        jSONObject.put("appc_price_amount_micros", getPrice().getAppc().getMicros());
        jSONObject.put("fiat_price", getPrice().getLabel());
        jSONObject.put("fiat_price_currency_code", getPrice().getCurrency());
        jSONObject.put("fiat_price_amount_micros", getPrice().getMicros());
        jSONObject.put("title", getTitle());
        String description = getDescription();
        if (description != null) {
            jSONObject.put("description", description);
        }
        String string = jSONObject.toString();
        Intrinsics.checkNotNullExpressionValue(string, "JSONObject().apply {\n   …t) }\n        }.toString()");
        return string;
    }
}
