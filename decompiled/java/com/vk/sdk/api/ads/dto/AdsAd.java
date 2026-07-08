package com.vk.sdk.api.ads.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsAd.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000@\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0018\u0002\n\u0002\b=\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001Bí\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\t\u0012\u0006\u0010\n\u001a\u00020\u0003\u0012\u0006\u0010\u000b\u001a\u00020\f\u0012\u0006\u0010\r\u001a\u00020\u000e\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0018\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0018\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u0018\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u001eJ\t\u0010=\u001a\u00020\u0003HÆ\u0003J\u0010\u0010>\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010?\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010@\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010A\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010B\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010C\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010D\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u000b\u0010E\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\u000b\u0010F\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\u000b\u0010G\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\t\u0010H\u001a\u00020\u0003HÆ\u0003J\u0010\u0010I\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u000b\u0010J\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\u000b\u0010K\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\t\u0010L\u001a\u00020\u0006HÆ\u0003J\t\u0010M\u001a\u00020\u0003HÆ\u0003J\t\u0010N\u001a\u00020\tHÆ\u0003J\t\u0010O\u001a\u00020\u0003HÆ\u0003J\t\u0010P\u001a\u00020\fHÆ\u0003J\t\u0010Q\u001a\u00020\u000eHÆ\u0003J\u0010\u0010R\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\"J\u0086\u0002\u0010S\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\t2\b\b\u0002\u0010\n\u001a\u00020\u00032\b\b\u0002\u0010\u000b\u001a\u00020\f2\b\b\u0002\u0010\r\u001a\u00020\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u0018HÆ\u0001¢\u0006\u0002\u0010TJ\u0013\u0010U\u001a\u00020V2\b\u0010W\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010X\u001a\u00020\u0003HÖ\u0001J\t\u0010Y\u001a\u00020\fHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b!\u0010\"R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010 R\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010&R\u001a\u0010\u0016\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b'\u0010\"R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010 R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b)\u0010\"R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b*\u0010\"R\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u001a\u0010\u0014\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b-\u0010\"R\u001a\u0010\u0012\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b.\u0010\"R\u001a\u0010\u0013\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b/\u0010\"R\u0018\u0010\u0017\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u00101R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u00101R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00101R\u0016\u0010\n\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u0010 R\u001a\u0010\u001b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b5\u0010\"R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b6\u00101R\u0016\u0010\u000b\u001a\u00020\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00108R\u001a\u0010\u0015\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b9\u0010\"R\u0016\u0010\r\u001a\u00020\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b:\u0010;R\u0018\u0010\u001d\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u00101¨\u0006Z"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsAd;", "", "adFormat", "", "allLimit", "approved", "Lcom/vk/sdk/api/ads/dto/AdsAdApproved;", "campaignId", "costType", "Lcom/vk/sdk/api/ads/dto/AdsAdCostType;", "id", "name", "", "status", "Lcom/vk/sdk/api/ads/dto/AdsAdStatus;", "adPlatform", "category1Id", "category2Id", "cpc", "cpm", "cpa", "ocpm", "autobiddingMaxCost", "disclaimerMedical", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "disclaimerSpecialist", "disclaimerSupplements", "impressionsLimit", "impressionsLimited", "video", "(IILcom/vk/sdk/api/ads/dto/AdsAdApproved;ILcom/vk/sdk/api/ads/dto/AdsAdCostType;ILjava/lang/String;Lcom/vk/sdk/api/ads/dto/AdsAdStatus;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "getAdFormat", "()I", "getAdPlatform", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAllLimit", "getApproved", "()Lcom/vk/sdk/api/ads/dto/AdsAdApproved;", "getAutobiddingMaxCost", "getCampaignId", "getCategory1Id", "getCategory2Id", "getCostType", "()Lcom/vk/sdk/api/ads/dto/AdsAdCostType;", "getCpa", "getCpc", "getCpm", "getDisclaimerMedical", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getDisclaimerSpecialist", "getDisclaimerSupplements", "getId", "getImpressionsLimit", "getImpressionsLimited", "getName", "()Ljava/lang/String;", "getOcpm", "getStatus", "()Lcom/vk/sdk/api/ads/dto/AdsAdStatus;", "getVideo", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IILcom/vk/sdk/api/ads/dto/AdsAdApproved;ILcom/vk/sdk/api/ads/dto/AdsAdCostType;ILjava/lang/String;Lcom/vk/sdk/api/ads/dto/AdsAdStatus;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)Lcom/vk/sdk/api/ads/dto/AdsAd;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsAd {

    @SerializedName(FirebaseAnalytics.Param.AD_FORMAT)
    private final int adFormat;

    @SerializedName(FirebaseAnalytics.Param.AD_PLATFORM)
    private final Integer adPlatform;

    @SerializedName("all_limit")
    private final int allLimit;

    @SerializedName("approved")
    private final AdsAdApproved approved;

    @SerializedName("autobidding_max_cost")
    private final Integer autobiddingMaxCost;

    @SerializedName("campaign_id")
    private final int campaignId;

    @SerializedName("category1_id")
    private final Integer category1Id;

    @SerializedName("category2_id")
    private final Integer category2Id;

    @SerializedName("cost_type")
    private final AdsAdCostType costType;

    @SerializedName("cpa")
    private final Integer cpa;

    @SerializedName("cpc")
    private final Integer cpc;

    @SerializedName("cpm")
    private final Integer cpm;

    @SerializedName("disclaimer_medical")
    private final BaseBoolInt disclaimerMedical;

    @SerializedName("disclaimer_specialist")
    private final BaseBoolInt disclaimerSpecialist;

    @SerializedName("disclaimer_supplements")
    private final BaseBoolInt disclaimerSupplements;

    @SerializedName("id")
    private final int id;

    @SerializedName("impressions_limit")
    private final Integer impressionsLimit;

    @SerializedName("impressions_limited")
    private final BaseBoolInt impressionsLimited;

    @SerializedName("name")
    private final String name;

    @SerializedName("ocpm")
    private final Integer ocpm;

    @SerializedName("status")
    private final AdsAdStatus status;

    @SerializedName("video")
    private final BaseBoolInt video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAdFormat() {
        return this.adFormat;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getCategory1Id() {
        return this.category1Id;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getCategory2Id() {
        return this.category2Id;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getCpc() {
        return this.cpc;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Integer getCpm() {
        return this.cpm;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getCpa() {
        return this.cpa;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getOcpm() {
        return this.ocpm;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Integer getAutobiddingMaxCost() {
        return this.autobiddingMaxCost;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final BaseBoolInt getDisclaimerMedical() {
        return this.disclaimerMedical;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final BaseBoolInt getDisclaimerSpecialist() {
        return this.disclaimerSpecialist;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final BaseBoolInt getDisclaimerSupplements() {
        return this.disclaimerSupplements;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getAllLimit() {
        return this.allLimit;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Integer getImpressionsLimit() {
        return this.impressionsLimit;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final BaseBoolInt getImpressionsLimited() {
        return this.impressionsLimited;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final BaseBoolInt getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final AdsAdApproved getApproved() {
        return this.approved;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getCampaignId() {
        return this.campaignId;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final AdsAdCostType getCostType() {
        return this.costType;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getName() {
        return this.name;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final AdsAdStatus getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getAdPlatform() {
        return this.adPlatform;
    }

    public final AdsAd copy(int adFormat, int allLimit, AdsAdApproved approved, int campaignId, AdsAdCostType costType, int id, String name, AdsAdStatus status, Integer adPlatform, Integer category1Id, Integer category2Id, Integer cpc, Integer cpm, Integer cpa, Integer ocpm, Integer autobiddingMaxCost, BaseBoolInt disclaimerMedical, BaseBoolInt disclaimerSpecialist, BaseBoolInt disclaimerSupplements, Integer impressionsLimit, BaseBoolInt impressionsLimited, BaseBoolInt video) {
        Intrinsics.checkNotNullParameter(approved, "approved");
        Intrinsics.checkNotNullParameter(costType, "costType");
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(status, "status");
        return new AdsAd(adFormat, allLimit, approved, campaignId, costType, id, name, status, adPlatform, category1Id, category2Id, cpc, cpm, cpa, ocpm, autobiddingMaxCost, disclaimerMedical, disclaimerSpecialist, disclaimerSupplements, impressionsLimit, impressionsLimited, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsAd)) {
            return false;
        }
        AdsAd adsAd = (AdsAd) other;
        return this.adFormat == adsAd.adFormat && this.allLimit == adsAd.allLimit && this.approved == adsAd.approved && this.campaignId == adsAd.campaignId && this.costType == adsAd.costType && this.id == adsAd.id && Intrinsics.areEqual(this.name, adsAd.name) && this.status == adsAd.status && Intrinsics.areEqual(this.adPlatform, adsAd.adPlatform) && Intrinsics.areEqual(this.category1Id, adsAd.category1Id) && Intrinsics.areEqual(this.category2Id, adsAd.category2Id) && Intrinsics.areEqual(this.cpc, adsAd.cpc) && Intrinsics.areEqual(this.cpm, adsAd.cpm) && Intrinsics.areEqual(this.cpa, adsAd.cpa) && Intrinsics.areEqual(this.ocpm, adsAd.ocpm) && Intrinsics.areEqual(this.autobiddingMaxCost, adsAd.autobiddingMaxCost) && this.disclaimerMedical == adsAd.disclaimerMedical && this.disclaimerSpecialist == adsAd.disclaimerSpecialist && this.disclaimerSupplements == adsAd.disclaimerSupplements && Intrinsics.areEqual(this.impressionsLimit, adsAd.impressionsLimit) && this.impressionsLimited == adsAd.impressionsLimited && this.video == adsAd.video;
    }

    public int hashCode() {
        int iHashCode = ((((((((((((((this.adFormat * 31) + this.allLimit) * 31) + this.approved.hashCode()) * 31) + this.campaignId) * 31) + this.costType.hashCode()) * 31) + this.id) * 31) + this.name.hashCode()) * 31) + this.status.hashCode()) * 31;
        Integer num = this.adPlatform;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.category1Id;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.category2Id;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.cpc;
        int iHashCode5 = (iHashCode4 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Integer num5 = this.cpm;
        int iHashCode6 = (iHashCode5 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.cpa;
        int iHashCode7 = (iHashCode6 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.ocpm;
        int iHashCode8 = (iHashCode7 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.autobiddingMaxCost;
        int iHashCode9 = (iHashCode8 + (num8 == null ? 0 : num8.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.disclaimerMedical;
        int iHashCode10 = (iHashCode9 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.disclaimerSpecialist;
        int iHashCode11 = (iHashCode10 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.disclaimerSupplements;
        int iHashCode12 = (iHashCode11 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        Integer num9 = this.impressionsLimit;
        int iHashCode13 = (iHashCode12 + (num9 == null ? 0 : num9.hashCode())) * 31;
        BaseBoolInt baseBoolInt4 = this.impressionsLimited;
        int iHashCode14 = (iHashCode13 + (baseBoolInt4 == null ? 0 : baseBoolInt4.hashCode())) * 31;
        BaseBoolInt baseBoolInt5 = this.video;
        return iHashCode14 + (baseBoolInt5 != null ? baseBoolInt5.hashCode() : 0);
    }

    public String toString() {
        return "AdsAd(adFormat=" + this.adFormat + ", allLimit=" + this.allLimit + ", approved=" + this.approved + ", campaignId=" + this.campaignId + ", costType=" + this.costType + ", id=" + this.id + ", name=" + this.name + ", status=" + this.status + ", adPlatform=" + this.adPlatform + ", category1Id=" + this.category1Id + ", category2Id=" + this.category2Id + ", cpc=" + this.cpc + ", cpm=" + this.cpm + ", cpa=" + this.cpa + ", ocpm=" + this.ocpm + ", autobiddingMaxCost=" + this.autobiddingMaxCost + ", disclaimerMedical=" + this.disclaimerMedical + ", disclaimerSpecialist=" + this.disclaimerSpecialist + ", disclaimerSupplements=" + this.disclaimerSupplements + ", impressionsLimit=" + this.impressionsLimit + ", impressionsLimited=" + this.impressionsLimited + ", video=" + this.video + ')';
    }

    public AdsAd(int i, int i2, AdsAdApproved approved, int i3, AdsAdCostType costType, int i4, String name, AdsAdStatus status, Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, Integer num9, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5) {
        Intrinsics.checkNotNullParameter(approved, "approved");
        Intrinsics.checkNotNullParameter(costType, "costType");
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(status, "status");
        this.adFormat = i;
        this.allLimit = i2;
        this.approved = approved;
        this.campaignId = i3;
        this.costType = costType;
        this.id = i4;
        this.name = name;
        this.status = status;
        this.adPlatform = num;
        this.category1Id = num2;
        this.category2Id = num3;
        this.cpc = num4;
        this.cpm = num5;
        this.cpa = num6;
        this.ocpm = num7;
        this.autobiddingMaxCost = num8;
        this.disclaimerMedical = baseBoolInt;
        this.disclaimerSpecialist = baseBoolInt2;
        this.disclaimerSupplements = baseBoolInt3;
        this.impressionsLimit = num9;
        this.impressionsLimited = baseBoolInt4;
        this.video = baseBoolInt5;
    }

    public /* synthetic */ AdsAd(int i, int i2, AdsAdApproved adsAdApproved, int i3, AdsAdCostType adsAdCostType, int i4, String str, AdsAdStatus adsAdStatus, Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, Integer num9, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, adsAdApproved, i3, adsAdCostType, i4, str, adsAdStatus, (i5 & 256) != 0 ? null : num, (i5 & 512) != 0 ? null : num2, (i5 & 1024) != 0 ? null : num3, (i5 & 2048) != 0 ? null : num4, (i5 & 4096) != 0 ? null : num5, (i5 & 8192) != 0 ? null : num6, (i5 & 16384) != 0 ? null : num7, (32768 & i5) != 0 ? null : num8, (65536 & i5) != 0 ? null : baseBoolInt, (131072 & i5) != 0 ? null : baseBoolInt2, (262144 & i5) != 0 ? null : baseBoolInt3, (524288 & i5) != 0 ? null : num9, (1048576 & i5) != 0 ? null : baseBoolInt4, (i5 & 2097152) != 0 ? null : baseBoolInt5);
    }

    public final int getAdFormat() {
        return this.adFormat;
    }

    public final int getAllLimit() {
        return this.allLimit;
    }

    public final AdsAdApproved getApproved() {
        return this.approved;
    }

    public final int getCampaignId() {
        return this.campaignId;
    }

    public final AdsAdCostType getCostType() {
        return this.costType;
    }

    public final int getId() {
        return this.id;
    }

    public final String getName() {
        return this.name;
    }

    public final AdsAdStatus getStatus() {
        return this.status;
    }

    public final Integer getAdPlatform() {
        return this.adPlatform;
    }

    public final Integer getCategory1Id() {
        return this.category1Id;
    }

    public final Integer getCategory2Id() {
        return this.category2Id;
    }

    public final Integer getCpc() {
        return this.cpc;
    }

    public final Integer getCpm() {
        return this.cpm;
    }

    public final Integer getCpa() {
        return this.cpa;
    }

    public final Integer getOcpm() {
        return this.ocpm;
    }

    public final Integer getAutobiddingMaxCost() {
        return this.autobiddingMaxCost;
    }

    public final BaseBoolInt getDisclaimerMedical() {
        return this.disclaimerMedical;
    }

    public final BaseBoolInt getDisclaimerSpecialist() {
        return this.disclaimerSpecialist;
    }

    public final BaseBoolInt getDisclaimerSupplements() {
        return this.disclaimerSupplements;
    }

    public final Integer getImpressionsLimit() {
        return this.impressionsLimit;
    }

    public final BaseBoolInt getImpressionsLimited() {
        return this.impressionsLimited;
    }

    public final BaseBoolInt getVideo() {
        return this.video;
    }
}
