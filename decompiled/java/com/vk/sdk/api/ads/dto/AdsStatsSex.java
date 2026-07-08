package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsStatsSex.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0007\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\u0007J\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u0010\u0010\u000f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0006HÆ\u0003J2\u0010\u0011\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u0012J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0019HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\u000b\u0010\tR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u001a"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsStatsSex;", "", "clicksRate", "", "impressionsRate", "value", "Lcom/vk/sdk/api/ads/dto/AdsStatsSexValue;", "(Ljava/lang/Float;Ljava/lang/Float;Lcom/vk/sdk/api/ads/dto/AdsStatsSexValue;)V", "getClicksRate", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getImpressionsRate", "getValue", "()Lcom/vk/sdk/api/ads/dto/AdsStatsSexValue;", "component1", "component2", "component3", "copy", "(Ljava/lang/Float;Ljava/lang/Float;Lcom/vk/sdk/api/ads/dto/AdsStatsSexValue;)Lcom/vk/sdk/api/ads/dto/AdsStatsSex;", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsStatsSex {

    @SerializedName("clicks_rate")
    private final Float clicksRate;

    @SerializedName("impressions_rate")
    private final Float impressionsRate;

    @SerializedName("value")
    private final AdsStatsSexValue value;

    public AdsStatsSex() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ AdsStatsSex copy$default(AdsStatsSex adsStatsSex, Float f, Float f2, AdsStatsSexValue adsStatsSexValue, int i, Object obj) {
        if ((i & 1) != 0) {
            f = adsStatsSex.clicksRate;
        }
        if ((i & 2) != 0) {
            f2 = adsStatsSex.impressionsRate;
        }
        if ((i & 4) != 0) {
            adsStatsSexValue = adsStatsSex.value;
        }
        return adsStatsSex.copy(f, f2, adsStatsSexValue);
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
    public final AdsStatsSexValue getValue() {
        return this.value;
    }

    public final AdsStatsSex copy(Float clicksRate, Float impressionsRate, AdsStatsSexValue value) {
        return new AdsStatsSex(clicksRate, impressionsRate, value);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsStatsSex)) {
            return false;
        }
        AdsStatsSex adsStatsSex = (AdsStatsSex) other;
        return Intrinsics.areEqual((Object) this.clicksRate, (Object) adsStatsSex.clicksRate) && Intrinsics.areEqual((Object) this.impressionsRate, (Object) adsStatsSex.impressionsRate) && this.value == adsStatsSex.value;
    }

    public int hashCode() {
        Float f = this.clicksRate;
        int iHashCode = (f == null ? 0 : f.hashCode()) * 31;
        Float f2 = this.impressionsRate;
        int iHashCode2 = (iHashCode + (f2 == null ? 0 : f2.hashCode())) * 31;
        AdsStatsSexValue adsStatsSexValue = this.value;
        return iHashCode2 + (adsStatsSexValue != null ? adsStatsSexValue.hashCode() : 0);
    }

    public String toString() {
        return "AdsStatsSex(clicksRate=" + this.clicksRate + ", impressionsRate=" + this.impressionsRate + ", value=" + this.value + ')';
    }

    public AdsStatsSex(Float f, Float f2, AdsStatsSexValue adsStatsSexValue) {
        this.clicksRate = f;
        this.impressionsRate = f2;
        this.value = adsStatsSexValue;
    }

    public /* synthetic */ AdsStatsSex(Float f, Float f2, AdsStatsSexValue adsStatsSexValue, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : f, (i & 2) != 0 ? null : f2, (i & 4) != 0 ? null : adsStatsSexValue);
    }

    public final Float getClicksRate() {
        return this.clicksRate;
    }

    public final Float getImpressionsRate() {
        return this.impressionsRate;
    }

    public final AdsStatsSexValue getValue() {
        return this.value;
    }
}
