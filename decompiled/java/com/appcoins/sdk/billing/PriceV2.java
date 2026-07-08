package com.appcoins.sdk.billing;

import com.google.firebase.analytics.FirebaseAnalytics;
import kotlin.Metadata;
import kotlin.UByte$$ExternalSyntheticBackport0;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SkuDetailsV2.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u0006\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0010\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B-\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\t¢\u0006\u0002\u0010\nJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0007HÆ\u0003J\t\u0010\u0017\u001a\u00020\tHÆ\u0003J;\u0010\u0018\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\tHÆ\u0001J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u001dHÖ\u0001J\t\u0010\u001e\u001a\u00020\u0003HÖ\u0001R\u0011\u0010\b\u001a\u00020\t¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000eR\u0011\u0010\u0006\u001a\u00020\u0007¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0011\u0010\u0005\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u000e¨\u0006\u001f"}, d2 = {"Lcom/appcoins/sdk/billing/PriceV2;", "", FirebaseAnalytics.Param.CURRENCY, "", "label", "symbol", "micros", "", "appc", "Lcom/appcoins/sdk/billing/AppcV2;", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;DLcom/appcoins/sdk/billing/AppcV2;)V", "getAppc", "()Lcom/appcoins/sdk/billing/AppcV2;", "getCurrency", "()Ljava/lang/String;", "getLabel", "getMicros", "()D", "getSymbol", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "", "toString", "appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class PriceV2 {
    private final AppcV2 appc;
    private final String currency;
    private final String label;
    private final double micros;
    private final String symbol;

    public static /* synthetic */ PriceV2 copy$default(PriceV2 priceV2, String str, String str2, String str3, double d, AppcV2 appcV2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = priceV2.currency;
        }
        if ((i & 2) != 0) {
            str2 = priceV2.label;
        }
        String str4 = str2;
        if ((i & 4) != 0) {
            str3 = priceV2.symbol;
        }
        String str5 = str3;
        if ((i & 8) != 0) {
            d = priceV2.micros;
        }
        double d2 = d;
        if ((i & 16) != 0) {
            appcV2 = priceV2.appc;
        }
        return priceV2.copy(str, str4, str5, d2, appcV2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getCurrency() {
        return this.currency;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getLabel() {
        return this.label;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getSymbol() {
        return this.symbol;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final double getMicros() {
        return this.micros;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final AppcV2 getAppc() {
        return this.appc;
    }

    public final PriceV2 copy(String currency, String label, String symbol, double micros, AppcV2 appc) {
        Intrinsics.checkNotNullParameter(currency, "currency");
        Intrinsics.checkNotNullParameter(label, "label");
        Intrinsics.checkNotNullParameter(symbol, "symbol");
        Intrinsics.checkNotNullParameter(appc, "appc");
        return new PriceV2(currency, label, symbol, micros, appc);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PriceV2)) {
            return false;
        }
        PriceV2 priceV2 = (PriceV2) other;
        return Intrinsics.areEqual(this.currency, priceV2.currency) && Intrinsics.areEqual(this.label, priceV2.label) && Intrinsics.areEqual(this.symbol, priceV2.symbol) && Intrinsics.areEqual((Object) Double.valueOf(this.micros), (Object) Double.valueOf(priceV2.micros)) && Intrinsics.areEqual(this.appc, priceV2.appc);
    }

    public int hashCode() {
        return (((((((this.currency.hashCode() * 31) + this.label.hashCode()) * 31) + this.symbol.hashCode()) * 31) + UByte$$ExternalSyntheticBackport0.m(this.micros)) * 31) + this.appc.hashCode();
    }

    public String toString() {
        return "PriceV2(currency=" + this.currency + ", label=" + this.label + ", symbol=" + this.symbol + ", micros=" + this.micros + ", appc=" + this.appc + ')';
    }

    public PriceV2(String currency, String label, String symbol, double d, AppcV2 appc) {
        Intrinsics.checkNotNullParameter(currency, "currency");
        Intrinsics.checkNotNullParameter(label, "label");
        Intrinsics.checkNotNullParameter(symbol, "symbol");
        Intrinsics.checkNotNullParameter(appc, "appc");
        this.currency = currency;
        this.label = label;
        this.symbol = symbol;
        this.micros = d;
        this.appc = appc;
    }

    public final String getCurrency() {
        return this.currency;
    }

    public final String getLabel() {
        return this.label;
    }

    public final String getSymbol() {
        return this.symbol;
    }

    public final double getMicros() {
        return this.micros;
    }

    public final AppcV2 getAppc() {
        return this.appc;
    }
}
