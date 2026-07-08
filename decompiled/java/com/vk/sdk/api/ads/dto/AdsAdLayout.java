package com.vk.sdk.api.ads.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsAdLayout.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\b\n\u0002\u0018\u0002\n\u0002\b\"\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001Bu\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\b\u0012\u0006\u0010\n\u001a\u00020\b\u0012\u0006\u0010\u000b\u001a\u00020\b\u0012\u0006\u0010\f\u001a\u00020\b\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011¢\u0006\u0002\u0010\u0012J\t\u0010%\u001a\u00020\u0003HÆ\u0003J\u000b\u0010&\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010'\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010 J\u000b\u0010(\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\t\u0010)\u001a\u00020\u0003HÆ\u0003J\t\u0010*\u001a\u00020\u0006HÆ\u0003J\t\u0010+\u001a\u00020\bHÆ\u0003J\t\u0010,\u001a\u00020\bHÆ\u0003J\t\u0010-\u001a\u00020\bHÆ\u0003J\t\u0010.\u001a\u00020\bHÆ\u0003J\t\u0010/\u001a\u00020\bHÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\bHÆ\u0003J\u008e\u0001\u00101\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\b2\b\b\u0002\u0010\n\u001a\u00020\b2\b\b\u0002\u0010\u000b\u001a\u00020\b2\b\b\u0002\u0010\f\u001a\u00020\b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011HÆ\u0001¢\u0006\u0002\u00102J\u0013\u00103\u001a\u0002042\b\u00105\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00106\u001a\u00020\u0003HÖ\u0001J\t\u00107\u001a\u00020\bHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0014R\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u0016\u0010\t\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u0019R\u0016\u0010\n\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u0019R\u0018\u0010\r\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u0019R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u0019R\u0016\u0010\u000b\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u0019R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010!\u001a\u0004\b\u001f\u0010 R\u0016\u0010\f\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010\u0019R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010$¨\u00068"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsAdLayout;", "", "adFormat", "", "campaignId", "costType", "Lcom/vk/sdk/api/ads/dto/AdsAdCostType;", "description", "", "id", "imageSrc", "linkUrl", "title", "imageSrc2x", "linkDomain", "previewLink", "video", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "(IILcom/vk/sdk/api/ads/dto/AdsAdCostType;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "getAdFormat", "()I", "getCampaignId", "getCostType", "()Lcom/vk/sdk/api/ads/dto/AdsAdCostType;", "getDescription", "()Ljava/lang/String;", "getId", "getImageSrc", "getImageSrc2x", "getLinkDomain", "getLinkUrl", "getPreviewLink", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getTitle", "getVideo", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "component1", "component10", "component11", "component12", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IILcom/vk/sdk/api/ads/dto/AdsAdCostType;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)Lcom/vk/sdk/api/ads/dto/AdsAdLayout;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsAdLayout {

    @SerializedName(FirebaseAnalytics.Param.AD_FORMAT)
    private final int adFormat;

    @SerializedName("campaign_id")
    private final int campaignId;

    @SerializedName("cost_type")
    private final AdsAdCostType costType;

    @SerializedName("description")
    private final String description;

    @SerializedName("id")
    private final String id;

    @SerializedName("image_src")
    private final String imageSrc;

    @SerializedName("image_src_2x")
    private final String imageSrc2x;

    @SerializedName("link_domain")
    private final String linkDomain;

    @SerializedName("link_url")
    private final String linkUrl;

    @SerializedName("preview_link")
    private final Integer previewLink;

    @SerializedName("title")
    private final String title;

    @SerializedName("video")
    private final BaseBoolInt video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAdFormat() {
        return this.adFormat;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getLinkDomain() {
        return this.linkDomain;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getPreviewLink() {
        return this.previewLink;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseBoolInt getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getCampaignId() {
        return this.campaignId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final AdsAdCostType getCostType() {
        return this.costType;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getImageSrc() {
        return this.imageSrc;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getLinkUrl() {
        return this.linkUrl;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getImageSrc2x() {
        return this.imageSrc2x;
    }

    public final AdsAdLayout copy(int adFormat, int campaignId, AdsAdCostType costType, String description, String id, String imageSrc, String linkUrl, String title, String imageSrc2x, String linkDomain, Integer previewLink, BaseBoolInt video) {
        Intrinsics.checkNotNullParameter(costType, "costType");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(id, "id");
        Intrinsics.checkNotNullParameter(imageSrc, "imageSrc");
        Intrinsics.checkNotNullParameter(linkUrl, "linkUrl");
        Intrinsics.checkNotNullParameter(title, "title");
        return new AdsAdLayout(adFormat, campaignId, costType, description, id, imageSrc, linkUrl, title, imageSrc2x, linkDomain, previewLink, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsAdLayout)) {
            return false;
        }
        AdsAdLayout adsAdLayout = (AdsAdLayout) other;
        return this.adFormat == adsAdLayout.adFormat && this.campaignId == adsAdLayout.campaignId && this.costType == adsAdLayout.costType && Intrinsics.areEqual(this.description, adsAdLayout.description) && Intrinsics.areEqual(this.id, adsAdLayout.id) && Intrinsics.areEqual(this.imageSrc, adsAdLayout.imageSrc) && Intrinsics.areEqual(this.linkUrl, adsAdLayout.linkUrl) && Intrinsics.areEqual(this.title, adsAdLayout.title) && Intrinsics.areEqual(this.imageSrc2x, adsAdLayout.imageSrc2x) && Intrinsics.areEqual(this.linkDomain, adsAdLayout.linkDomain) && Intrinsics.areEqual(this.previewLink, adsAdLayout.previewLink) && this.video == adsAdLayout.video;
    }

    public int hashCode() {
        int iHashCode = ((((((((((((((this.adFormat * 31) + this.campaignId) * 31) + this.costType.hashCode()) * 31) + this.description.hashCode()) * 31) + this.id.hashCode()) * 31) + this.imageSrc.hashCode()) * 31) + this.linkUrl.hashCode()) * 31) + this.title.hashCode()) * 31;
        String str = this.imageSrc2x;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.linkDomain;
        int iHashCode3 = (iHashCode2 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num = this.previewLink;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.video;
        return iHashCode4 + (baseBoolInt != null ? baseBoolInt.hashCode() : 0);
    }

    public String toString() {
        return "AdsAdLayout(adFormat=" + this.adFormat + ", campaignId=" + this.campaignId + ", costType=" + this.costType + ", description=" + this.description + ", id=" + this.id + ", imageSrc=" + this.imageSrc + ", linkUrl=" + this.linkUrl + ", title=" + this.title + ", imageSrc2x=" + this.imageSrc2x + ", linkDomain=" + this.linkDomain + ", previewLink=" + this.previewLink + ", video=" + this.video + ')';
    }

    public AdsAdLayout(int i, int i2, AdsAdCostType costType, String description, String id, String imageSrc, String linkUrl, String title, String str, String str2, Integer num, BaseBoolInt baseBoolInt) {
        Intrinsics.checkNotNullParameter(costType, "costType");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(id, "id");
        Intrinsics.checkNotNullParameter(imageSrc, "imageSrc");
        Intrinsics.checkNotNullParameter(linkUrl, "linkUrl");
        Intrinsics.checkNotNullParameter(title, "title");
        this.adFormat = i;
        this.campaignId = i2;
        this.costType = costType;
        this.description = description;
        this.id = id;
        this.imageSrc = imageSrc;
        this.linkUrl = linkUrl;
        this.title = title;
        this.imageSrc2x = str;
        this.linkDomain = str2;
        this.previewLink = num;
        this.video = baseBoolInt;
    }

    public /* synthetic */ AdsAdLayout(int i, int i2, AdsAdCostType adsAdCostType, String str, String str2, String str3, String str4, String str5, String str6, String str7, Integer num, BaseBoolInt baseBoolInt, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, adsAdCostType, str, str2, str3, str4, str5, (i3 & 256) != 0 ? null : str6, (i3 & 512) != 0 ? null : str7, (i3 & 1024) != 0 ? null : num, (i3 & 2048) != 0 ? null : baseBoolInt);
    }

    public final int getAdFormat() {
        return this.adFormat;
    }

    public final int getCampaignId() {
        return this.campaignId;
    }

    public final AdsAdCostType getCostType() {
        return this.costType;
    }

    public final String getDescription() {
        return this.description;
    }

    public final String getId() {
        return this.id;
    }

    public final String getImageSrc() {
        return this.imageSrc;
    }

    public final String getLinkUrl() {
        return this.linkUrl;
    }

    public final String getTitle() {
        return this.title;
    }

    public final String getImageSrc2x() {
        return this.imageSrc2x;
    }

    public final String getLinkDomain() {
        return this.linkDomain;
    }

    public final Integer getPreviewLink() {
        return this.previewLink;
    }

    public final BaseBoolInt getVideo() {
        return this.video;
    }
}
