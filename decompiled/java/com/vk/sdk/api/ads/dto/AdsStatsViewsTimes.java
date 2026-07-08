package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsStatsViewsTimes.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0002\b#\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u0089\u0001\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000fJ\u0010\u0010\u001e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010 \u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010!\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\"\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010#\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u000b\u0010$\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010%\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010&\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010'\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010(\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0092\u0001\u0010)\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010*J\u0013\u0010+\u001a\u00020,2\b\u0010-\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010.\u001a\u00020\u0003HÖ\u0001J\t\u0010/\u001a\u00020\bHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0010\u0010\u0011R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0013\u0010\u0011R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0014\u0010\u0011R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0015\u0010\u0011R\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0016\u0010\u0011R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0017\u0010\u0011R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u001a\u0010\u0011R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u001b\u0010\u0011R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u001c\u0010\u0011R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u001d\u0010\u0011¨\u00060"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsStatsViewsTimes;", "", "viewsAdsTimes1", "", "viewsAdsTimes2", "viewsAdsTimes3", "viewsAdsTimes4", "viewsAdsTimes5", "", "viewsAdsTimes6", "viewsAdsTimes7", "viewsAdsTimes8", "viewsAdsTimes9", "viewsAdsTimes10", "viewsAdsTimes11Plus", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getViewsAdsTimes1", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getViewsAdsTimes10", "getViewsAdsTimes11Plus", "getViewsAdsTimes2", "getViewsAdsTimes3", "getViewsAdsTimes4", "getViewsAdsTimes5", "()Ljava/lang/String;", "getViewsAdsTimes6", "getViewsAdsTimes7", "getViewsAdsTimes8", "getViewsAdsTimes9", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/ads/dto/AdsStatsViewsTimes;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsStatsViewsTimes {

    @SerializedName("views_ads_times_1")
    private final Integer viewsAdsTimes1;

    @SerializedName("views_ads_times_10")
    private final Integer viewsAdsTimes10;

    @SerializedName("views_ads_times_11_plus")
    private final Integer viewsAdsTimes11Plus;

    @SerializedName("views_ads_times_2")
    private final Integer viewsAdsTimes2;

    @SerializedName("views_ads_times_3")
    private final Integer viewsAdsTimes3;

    @SerializedName("views_ads_times_4")
    private final Integer viewsAdsTimes4;

    @SerializedName("views_ads_times_5")
    private final String viewsAdsTimes5;

    @SerializedName("views_ads_times_6")
    private final Integer viewsAdsTimes6;

    @SerializedName("views_ads_times_7")
    private final Integer viewsAdsTimes7;

    @SerializedName("views_ads_times_8")
    private final Integer viewsAdsTimes8;

    @SerializedName("views_ads_times_9")
    private final Integer viewsAdsTimes9;

    public AdsStatsViewsTimes() {
        this(null, null, null, null, null, null, null, null, null, null, null, 2047, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getViewsAdsTimes1() {
        return this.viewsAdsTimes1;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getViewsAdsTimes10() {
        return this.viewsAdsTimes10;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getViewsAdsTimes11Plus() {
        return this.viewsAdsTimes11Plus;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getViewsAdsTimes2() {
        return this.viewsAdsTimes2;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getViewsAdsTimes3() {
        return this.viewsAdsTimes3;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getViewsAdsTimes4() {
        return this.viewsAdsTimes4;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getViewsAdsTimes5() {
        return this.viewsAdsTimes5;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getViewsAdsTimes6() {
        return this.viewsAdsTimes6;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getViewsAdsTimes7() {
        return this.viewsAdsTimes7;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getViewsAdsTimes8() {
        return this.viewsAdsTimes8;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getViewsAdsTimes9() {
        return this.viewsAdsTimes9;
    }

    public final AdsStatsViewsTimes copy(Integer viewsAdsTimes1, Integer viewsAdsTimes2, Integer viewsAdsTimes3, Integer viewsAdsTimes4, String viewsAdsTimes5, Integer viewsAdsTimes6, Integer viewsAdsTimes7, Integer viewsAdsTimes8, Integer viewsAdsTimes9, Integer viewsAdsTimes10, Integer viewsAdsTimes11Plus) {
        return new AdsStatsViewsTimes(viewsAdsTimes1, viewsAdsTimes2, viewsAdsTimes3, viewsAdsTimes4, viewsAdsTimes5, viewsAdsTimes6, viewsAdsTimes7, viewsAdsTimes8, viewsAdsTimes9, viewsAdsTimes10, viewsAdsTimes11Plus);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsStatsViewsTimes)) {
            return false;
        }
        AdsStatsViewsTimes adsStatsViewsTimes = (AdsStatsViewsTimes) other;
        return Intrinsics.areEqual(this.viewsAdsTimes1, adsStatsViewsTimes.viewsAdsTimes1) && Intrinsics.areEqual(this.viewsAdsTimes2, adsStatsViewsTimes.viewsAdsTimes2) && Intrinsics.areEqual(this.viewsAdsTimes3, adsStatsViewsTimes.viewsAdsTimes3) && Intrinsics.areEqual(this.viewsAdsTimes4, adsStatsViewsTimes.viewsAdsTimes4) && Intrinsics.areEqual(this.viewsAdsTimes5, adsStatsViewsTimes.viewsAdsTimes5) && Intrinsics.areEqual(this.viewsAdsTimes6, adsStatsViewsTimes.viewsAdsTimes6) && Intrinsics.areEqual(this.viewsAdsTimes7, adsStatsViewsTimes.viewsAdsTimes7) && Intrinsics.areEqual(this.viewsAdsTimes8, adsStatsViewsTimes.viewsAdsTimes8) && Intrinsics.areEqual(this.viewsAdsTimes9, adsStatsViewsTimes.viewsAdsTimes9) && Intrinsics.areEqual(this.viewsAdsTimes10, adsStatsViewsTimes.viewsAdsTimes10) && Intrinsics.areEqual(this.viewsAdsTimes11Plus, adsStatsViewsTimes.viewsAdsTimes11Plus);
    }

    public int hashCode() {
        Integer num = this.viewsAdsTimes1;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.viewsAdsTimes2;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.viewsAdsTimes3;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.viewsAdsTimes4;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str = this.viewsAdsTimes5;
        int iHashCode5 = (iHashCode4 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num5 = this.viewsAdsTimes6;
        int iHashCode6 = (iHashCode5 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.viewsAdsTimes7;
        int iHashCode7 = (iHashCode6 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.viewsAdsTimes8;
        int iHashCode8 = (iHashCode7 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.viewsAdsTimes9;
        int iHashCode9 = (iHashCode8 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.viewsAdsTimes10;
        int iHashCode10 = (iHashCode9 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.viewsAdsTimes11Plus;
        return iHashCode10 + (num10 != null ? num10.hashCode() : 0);
    }

    public String toString() {
        return "AdsStatsViewsTimes(viewsAdsTimes1=" + this.viewsAdsTimes1 + ", viewsAdsTimes2=" + this.viewsAdsTimes2 + ", viewsAdsTimes3=" + this.viewsAdsTimes3 + ", viewsAdsTimes4=" + this.viewsAdsTimes4 + ", viewsAdsTimes5=" + this.viewsAdsTimes5 + ", viewsAdsTimes6=" + this.viewsAdsTimes6 + ", viewsAdsTimes7=" + this.viewsAdsTimes7 + ", viewsAdsTimes8=" + this.viewsAdsTimes8 + ", viewsAdsTimes9=" + this.viewsAdsTimes9 + ", viewsAdsTimes10=" + this.viewsAdsTimes10 + ", viewsAdsTimes11Plus=" + this.viewsAdsTimes11Plus + ')';
    }

    public AdsStatsViewsTimes(Integer num, Integer num2, Integer num3, Integer num4, String str, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10) {
        this.viewsAdsTimes1 = num;
        this.viewsAdsTimes2 = num2;
        this.viewsAdsTimes3 = num3;
        this.viewsAdsTimes4 = num4;
        this.viewsAdsTimes5 = str;
        this.viewsAdsTimes6 = num5;
        this.viewsAdsTimes7 = num6;
        this.viewsAdsTimes8 = num7;
        this.viewsAdsTimes9 = num8;
        this.viewsAdsTimes10 = num9;
        this.viewsAdsTimes11Plus = num10;
    }

    public /* synthetic */ AdsStatsViewsTimes(Integer num, Integer num2, Integer num3, Integer num4, String str, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : str, (i & 32) != 0 ? null : num5, (i & 64) != 0 ? null : num6, (i & 128) != 0 ? null : num7, (i & 256) != 0 ? null : num8, (i & 512) != 0 ? null : num9, (i & 1024) == 0 ? num10 : null);
    }

    public final Integer getViewsAdsTimes1() {
        return this.viewsAdsTimes1;
    }

    public final Integer getViewsAdsTimes2() {
        return this.viewsAdsTimes2;
    }

    public final Integer getViewsAdsTimes3() {
        return this.viewsAdsTimes3;
    }

    public final Integer getViewsAdsTimes4() {
        return this.viewsAdsTimes4;
    }

    public final String getViewsAdsTimes5() {
        return this.viewsAdsTimes5;
    }

    public final Integer getViewsAdsTimes6() {
        return this.viewsAdsTimes6;
    }

    public final Integer getViewsAdsTimes7() {
        return this.viewsAdsTimes7;
    }

    public final Integer getViewsAdsTimes8() {
        return this.viewsAdsTimes8;
    }

    public final Integer getViewsAdsTimes9() {
        return this.viewsAdsTimes9;
    }

    public final Integer getViewsAdsTimes10() {
        return this.viewsAdsTimes10;
    }

    public final Integer getViewsAdsTimes11Plus() {
        return this.viewsAdsTimes11Plus;
    }
}
