package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsStatsSexAge.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0007\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\r\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\u0007J\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u0010\u0010\u000f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0006HÆ\u0003J2\u0010\u0011\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u0012J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0006HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\u000b\u0010\tR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsStatsSexAge;", "", "clicksRate", "", "impressionsRate", "value", "", "(Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/String;)V", "getClicksRate", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getImpressionsRate", "getValue", "()Ljava/lang/String;", "component1", "component2", "component3", "copy", "(Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/String;)Lcom/vk/sdk/api/ads/dto/AdsStatsSexAge;", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsStatsSexAge {

    @SerializedName("clicks_rate")
    private final Float clicksRate;

    @SerializedName("impressions_rate")
    private final Float impressionsRate;

    @SerializedName("value")
    private final String value;

    public AdsStatsSexAge() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ AdsStatsSexAge copy$default(AdsStatsSexAge adsStatsSexAge, Float f, Float f2, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            f = adsStatsSexAge.clicksRate;
        }
        if ((i & 2) != 0) {
            f2 = adsStatsSexAge.impressionsRate;
        }
        if ((i & 4) != 0) {
            str = adsStatsSexAge.value;
        }
        return adsStatsSexAge.copy(f, f2, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Float getClicksRate() {
        return this.clicksRate;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Float getImpressionsRate() {
        return this.impressionsRate;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getValue() {
        return this.value;
    }

    public final AdsStatsSexAge copy(Float clicksRate, Float impressionsRate, String value) {
        return new AdsStatsSexAge(clicksRate, impressionsRate, value);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsStatsSexAge)) {
            return false;
        }
        AdsStatsSexAge adsStatsSexAge = (AdsStatsSexAge) other;
        return Intrinsics.areEqual((Object) this.clicksRate, (Object) adsStatsSexAge.clicksRate) && Intrinsics.areEqual((Object) this.impressionsRate, (Object) adsStatsSexAge.impressionsRate) && Intrinsics.areEqual(this.value, adsStatsSexAge.value);
    }

    public int hashCode() {
        Float f = this.clicksRate;
        int iHashCode = (f == null ? 0 : f.hashCode()) * 31;
        Float f2 = this.impressionsRate;
        int iHashCode2 = (iHashCode + (f2 == null ? 0 : f2.hashCode())) * 31;
        String str = this.value;
        return iHashCode2 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "AdsStatsSexAge(clicksRate=" + this.clicksRate + ", impressionsRate=" + this.impressionsRate + ", value=" + this.value + ')';
    }

    public AdsStatsSexAge(Float f, Float f2, String str) {
        this.clicksRate = f;
        this.impressionsRate = f2;
        this.value = str;
    }

    public /* synthetic */ AdsStatsSexAge(Float f, Float f2, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : f, (i & 2) != 0 ? null : f2, (i & 4) != 0 ? null : str);
    }

    public final Float getClicksRate() {
        return this.clicksRate;
    }

    public final Float getImpressionsRate() {
        return this.impressionsRate;
    }

    public final String getValue() {
        return this.value;
    }
}
