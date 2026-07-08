package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsTargStats.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u0007\n\u0002\b \n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001Bm\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\rJ\t\u0010\u001a\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u001b\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001c\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001d\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001e\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\u001f\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010 \u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010!\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\"\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0011Jx\u0010#\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010$J\u0013\u0010%\u001a\u00020&2\b\u0010'\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010(\u001a\u00020\u0003HÖ\u0001J\t\u0010)\u001a\u00020*HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0010\u0010\u0011R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0013\u0010\u0011R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0014\u0010\u0011R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0015\u0010\u0011R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0016\u0010\u0011R\u001a\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0017\u0010\u0011R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0018\u0010\u0011R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0019\u0010\u0011¨\u0006+"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsTargStats;", "", "audienceCount", "", "recommendedCpc", "", "recommendedCpm", "recommendedCpc50", "recommendedCpm50", "recommendedCpc70", "recommendedCpm70", "recommendedCpc90", "recommendedCpm90", "(ILjava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;)V", "getAudienceCount", "()I", "getRecommendedCpc", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getRecommendedCpc50", "getRecommendedCpc70", "getRecommendedCpc90", "getRecommendedCpm", "getRecommendedCpm50", "getRecommendedCpm70", "getRecommendedCpm90", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ILjava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Float;)Lcom/vk/sdk/api/ads/dto/AdsTargStats;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsTargStats {

    @SerializedName("audience_count")
    private final int audienceCount;

    @SerializedName("recommended_cpc")
    private final Float recommendedCpc;

    @SerializedName("recommended_cpc_50")
    private final Float recommendedCpc50;

    @SerializedName("recommended_cpc_70")
    private final Float recommendedCpc70;

    @SerializedName("recommended_cpc_90")
    private final Float recommendedCpc90;

    @SerializedName("recommended_cpm")
    private final Float recommendedCpm;

    @SerializedName("recommended_cpm_50")
    private final Float recommendedCpm50;

    @SerializedName("recommended_cpm_70")
    private final Float recommendedCpm70;

    @SerializedName("recommended_cpm_90")
    private final Float recommendedCpm90;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAudienceCount() {
        return this.audienceCount;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Float getRecommendedCpc() {
        return this.recommendedCpc;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Float getRecommendedCpm() {
        return this.recommendedCpm;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Float getRecommendedCpc50() {
        return this.recommendedCpc50;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Float getRecommendedCpm50() {
        return this.recommendedCpm50;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Float getRecommendedCpc70() {
        return this.recommendedCpc70;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Float getRecommendedCpm70() {
        return this.recommendedCpm70;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Float getRecommendedCpc90() {
        return this.recommendedCpc90;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Float getRecommendedCpm90() {
        return this.recommendedCpm90;
    }

    public final AdsTargStats copy(int audienceCount, Float recommendedCpc, Float recommendedCpm, Float recommendedCpc50, Float recommendedCpm50, Float recommendedCpc70, Float recommendedCpm70, Float recommendedCpc90, Float recommendedCpm90) {
        return new AdsTargStats(audienceCount, recommendedCpc, recommendedCpm, recommendedCpc50, recommendedCpm50, recommendedCpc70, recommendedCpm70, recommendedCpc90, recommendedCpm90);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsTargStats)) {
            return false;
        }
        AdsTargStats adsTargStats = (AdsTargStats) other;
        return this.audienceCount == adsTargStats.audienceCount && Intrinsics.areEqual((Object) this.recommendedCpc, (Object) adsTargStats.recommendedCpc) && Intrinsics.areEqual((Object) this.recommendedCpm, (Object) adsTargStats.recommendedCpm) && Intrinsics.areEqual((Object) this.recommendedCpc50, (Object) adsTargStats.recommendedCpc50) && Intrinsics.areEqual((Object) this.recommendedCpm50, (Object) adsTargStats.recommendedCpm50) && Intrinsics.areEqual((Object) this.recommendedCpc70, (Object) adsTargStats.recommendedCpc70) && Intrinsics.areEqual((Object) this.recommendedCpm70, (Object) adsTargStats.recommendedCpm70) && Intrinsics.areEqual((Object) this.recommendedCpc90, (Object) adsTargStats.recommendedCpc90) && Intrinsics.areEqual((Object) this.recommendedCpm90, (Object) adsTargStats.recommendedCpm90);
    }

    public int hashCode() {
        int i = this.audienceCount * 31;
        Float f = this.recommendedCpc;
        int iHashCode = (i + (f == null ? 0 : f.hashCode())) * 31;
        Float f2 = this.recommendedCpm;
        int iHashCode2 = (iHashCode + (f2 == null ? 0 : f2.hashCode())) * 31;
        Float f3 = this.recommendedCpc50;
        int iHashCode3 = (iHashCode2 + (f3 == null ? 0 : f3.hashCode())) * 31;
        Float f4 = this.recommendedCpm50;
        int iHashCode4 = (iHashCode3 + (f4 == null ? 0 : f4.hashCode())) * 31;
        Float f5 = this.recommendedCpc70;
        int iHashCode5 = (iHashCode4 + (f5 == null ? 0 : f5.hashCode())) * 31;
        Float f6 = this.recommendedCpm70;
        int iHashCode6 = (iHashCode5 + (f6 == null ? 0 : f6.hashCode())) * 31;
        Float f7 = this.recommendedCpc90;
        int iHashCode7 = (iHashCode6 + (f7 == null ? 0 : f7.hashCode())) * 31;
        Float f8 = this.recommendedCpm90;
        return iHashCode7 + (f8 != null ? f8.hashCode() : 0);
    }

    public String toString() {
        return "AdsTargStats(audienceCount=" + this.audienceCount + ", recommendedCpc=" + this.recommendedCpc + ", recommendedCpm=" + this.recommendedCpm + ", recommendedCpc50=" + this.recommendedCpc50 + ", recommendedCpm50=" + this.recommendedCpm50 + ", recommendedCpc70=" + this.recommendedCpc70 + ", recommendedCpm70=" + this.recommendedCpm70 + ", recommendedCpc90=" + this.recommendedCpc90 + ", recommendedCpm90=" + this.recommendedCpm90 + ')';
    }

    public AdsTargStats(int i, Float f, Float f2, Float f3, Float f4, Float f5, Float f6, Float f7, Float f8) {
        this.audienceCount = i;
        this.recommendedCpc = f;
        this.recommendedCpm = f2;
        this.recommendedCpc50 = f3;
        this.recommendedCpm50 = f4;
        this.recommendedCpc70 = f5;
        this.recommendedCpm70 = f6;
        this.recommendedCpc90 = f7;
        this.recommendedCpm90 = f8;
    }

    public /* synthetic */ AdsTargStats(int i, Float f, Float f2, Float f3, Float f4, Float f5, Float f6, Float f7, Float f8, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : f, (i2 & 4) != 0 ? null : f2, (i2 & 8) != 0 ? null : f3, (i2 & 16) != 0 ? null : f4, (i2 & 32) != 0 ? null : f5, (i2 & 64) != 0 ? null : f6, (i2 & 128) != 0 ? null : f7, (i2 & 256) == 0 ? f8 : null);
    }

    public final int getAudienceCount() {
        return this.audienceCount;
    }

    public final Float getRecommendedCpc() {
        return this.recommendedCpc;
    }

    public final Float getRecommendedCpm() {
        return this.recommendedCpm;
    }

    public final Float getRecommendedCpc50() {
        return this.recommendedCpc50;
    }

    public final Float getRecommendedCpm50() {
        return this.recommendedCpm50;
    }

    public final Float getRecommendedCpc70() {
        return this.recommendedCpc70;
    }

    public final Float getRecommendedCpm70() {
        return this.recommendedCpm70;
    }

    public final Float getRecommendedCpc90() {
        return this.recommendedCpc90;
    }

    public final Float getRecommendedCpm90() {
        return this.recommendedCpm90;
    }
}
