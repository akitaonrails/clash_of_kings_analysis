package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketMarketItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b7\b\u0086\b\u0018\u00002\u00020\u0001Bµ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\t\u0012\u0006\u0010\n\u001a\u00020\u000b\u0012\u0006\u0010\f\u001a\u00020\r\u0012\u0006\u0010\u000e\u001a\u00020\u0007\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\u001aJ\t\u00104\u001a\u00020\u0003HÆ\u0003J\u0010\u00105\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010#J\u000b\u00106\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0010\u00107\u001a\u0004\u0018\u00010\u0014HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u00108\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u00109\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0010\u0010:\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010#J\u0010\u0010;\u001a\u0004\u0018\u00010\u0014HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010<\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\t\u0010=\u001a\u00020\u0005HÆ\u0003J\t\u0010>\u001a\u00020\u0007HÆ\u0003J\t\u0010?\u001a\u00020\tHÆ\u0003J\t\u0010@\u001a\u00020\u000bHÆ\u0003J\t\u0010A\u001a\u00020\rHÆ\u0003J\t\u0010B\u001a\u00020\u0007HÆ\u0003J\u000b\u0010C\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010D\u001a\u0004\u0018\u00010\u0007HÆ\u0003JÌ\u0001\u0010E\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\t2\b\b\u0002\u0010\n\u001a\u00020\u000b2\b\b\u0002\u0010\f\u001a\u00020\r2\b\b\u0002\u0010\u000e\u001a\u00020\u00072\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010FJ\u0013\u0010G\u001a\u00020\u00142\b\u0010H\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010I\u001a\u00020\tHÖ\u0001J\t\u0010J\u001a\u00020\u0007HÖ\u0001R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u001cR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010\u001cR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010!R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010$\u001a\u0004\b\"\u0010#R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010\u001cR\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010\u001cR\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u001a\u0010\u0013\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b\u0013\u0010)R\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b\u0018\u0010)R\u0016\u0010\n\u001a\u00020\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u0016\u0010\f\u001a\u00020\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010.R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u0010\u001cR\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u0010\u001cR\u0016\u0010\u000e\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u0010\u001cR\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u0010\u001cR\u001a\u0010\u0017\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010$\u001a\u0004\b3\u0010#¨\u0006K"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "", "availability", "Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;", "category", "Lcom/vk/sdk/api/market/dto/MarketMarketCategory;", "description", "", "id", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", FirebaseAnalytics.Param.PRICE, "Lcom/vk/sdk/api/market/dto/MarketPrice;", "title", "accessKey", "buttonTitle", "date", "externalId", "isFavorite", "", "thumbPhoto", "url", "variantsGroupingId", "isMainVariant", "sku", "(Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;Lcom/vk/sdk/api/market/dto/MarketMarketCategory;Ljava/lang/String;ILcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/String;)V", "getAccessKey", "()Ljava/lang/String;", "getAvailability", "()Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;", "getButtonTitle", "getCategory", "()Lcom/vk/sdk/api/market/dto/MarketMarketCategory;", "getDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDescription", "getExternalId", "getId", "()I", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getSku", "getThumbPhoto", "getTitle", "getUrl", "getVariantsGroupingId", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;Lcom/vk/sdk/api/market/dto/MarketMarketCategory;Ljava/lang/String;ILcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/String;)Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketMarketItem {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("availability")
    private final MarketMarketItemAvailability availability;

    @SerializedName("button_title")
    private final String buttonTitle;

    @SerializedName("category")
    private final MarketMarketCategory category;

    @SerializedName("date")
    private final Integer date;

    @SerializedName("description")
    private final String description;

    @SerializedName("external_id")
    private final String externalId;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_favorite")
    private final Boolean isFavorite;

    @SerializedName("is_main_variant")
    private final Boolean isMainVariant;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName(FirebaseAnalytics.Param.PRICE)
    private final MarketPrice price;

    @SerializedName("sku")
    private final String sku;

    @SerializedName("thumb_photo")
    private final String thumbPhoto;

    @SerializedName("title")
    private final String title;

    @SerializedName("url")
    private final String url;

    @SerializedName("variants_grouping_id")
    private final Integer variantsGroupingId;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MarketMarketItemAvailability getAvailability() {
        return this.availability;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getExternalId() {
        return this.externalId;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Boolean getIsFavorite() {
        return this.isFavorite;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getThumbPhoto() {
        return this.thumbPhoto;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getVariantsGroupingId() {
        return this.variantsGroupingId;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Boolean getIsMainVariant() {
        return this.isMainVariant;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getSku() {
        return this.sku;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final MarketMarketCategory getCategory() {
        return this.category;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final MarketPrice getPrice() {
        return this.price;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getButtonTitle() {
        return this.buttonTitle;
    }

    public final MarketMarketItem copy(MarketMarketItemAvailability availability, MarketMarketCategory category, String description, int id, UserId ownerId, MarketPrice price, String title, String accessKey, String buttonTitle, Integer date, String externalId, Boolean isFavorite, String thumbPhoto, String url, Integer variantsGroupingId, Boolean isMainVariant, String sku) {
        Intrinsics.checkNotNullParameter(availability, "availability");
        Intrinsics.checkNotNullParameter(category, "category");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(title, "title");
        return new MarketMarketItem(availability, category, description, id, ownerId, price, title, accessKey, buttonTitle, date, externalId, isFavorite, thumbPhoto, url, variantsGroupingId, isMainVariant, sku);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketMarketItem)) {
            return false;
        }
        MarketMarketItem marketMarketItem = (MarketMarketItem) other;
        return this.availability == marketMarketItem.availability && Intrinsics.areEqual(this.category, marketMarketItem.category) && Intrinsics.areEqual(this.description, marketMarketItem.description) && this.id == marketMarketItem.id && Intrinsics.areEqual(this.ownerId, marketMarketItem.ownerId) && Intrinsics.areEqual(this.price, marketMarketItem.price) && Intrinsics.areEqual(this.title, marketMarketItem.title) && Intrinsics.areEqual(this.accessKey, marketMarketItem.accessKey) && Intrinsics.areEqual(this.buttonTitle, marketMarketItem.buttonTitle) && Intrinsics.areEqual(this.date, marketMarketItem.date) && Intrinsics.areEqual(this.externalId, marketMarketItem.externalId) && Intrinsics.areEqual(this.isFavorite, marketMarketItem.isFavorite) && Intrinsics.areEqual(this.thumbPhoto, marketMarketItem.thumbPhoto) && Intrinsics.areEqual(this.url, marketMarketItem.url) && Intrinsics.areEqual(this.variantsGroupingId, marketMarketItem.variantsGroupingId) && Intrinsics.areEqual(this.isMainVariant, marketMarketItem.isMainVariant) && Intrinsics.areEqual(this.sku, marketMarketItem.sku);
    }

    public int hashCode() {
        int iHashCode = ((((((((((((this.availability.hashCode() * 31) + this.category.hashCode()) * 31) + this.description.hashCode()) * 31) + this.id) * 31) + this.ownerId.hashCode()) * 31) + this.price.hashCode()) * 31) + this.title.hashCode()) * 31;
        String str = this.accessKey;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.buttonTitle;
        int iHashCode3 = (iHashCode2 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num = this.date;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        String str3 = this.externalId;
        int iHashCode5 = (iHashCode4 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Boolean bool = this.isFavorite;
        int iHashCode6 = (iHashCode5 + (bool == null ? 0 : bool.hashCode())) * 31;
        String str4 = this.thumbPhoto;
        int iHashCode7 = (iHashCode6 + (str4 == null ? 0 : str4.hashCode())) * 31;
        String str5 = this.url;
        int iHashCode8 = (iHashCode7 + (str5 == null ? 0 : str5.hashCode())) * 31;
        Integer num2 = this.variantsGroupingId;
        int iHashCode9 = (iHashCode8 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Boolean bool2 = this.isMainVariant;
        int iHashCode10 = (iHashCode9 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        String str6 = this.sku;
        return iHashCode10 + (str6 != null ? str6.hashCode() : 0);
    }

    public String toString() {
        return "MarketMarketItem(availability=" + this.availability + ", category=" + this.category + ", description=" + this.description + ", id=" + this.id + ", ownerId=" + this.ownerId + ", price=" + this.price + ", title=" + this.title + ", accessKey=" + this.accessKey + ", buttonTitle=" + this.buttonTitle + ", date=" + this.date + ", externalId=" + this.externalId + ", isFavorite=" + this.isFavorite + ", thumbPhoto=" + this.thumbPhoto + ", url=" + this.url + ", variantsGroupingId=" + this.variantsGroupingId + ", isMainVariant=" + this.isMainVariant + ", sku=" + this.sku + ')';
    }

    public MarketMarketItem(MarketMarketItemAvailability availability, MarketMarketCategory category, String description, int i, UserId ownerId, MarketPrice price, String title, String str, String str2, Integer num, String str3, Boolean bool, String str4, String str5, Integer num2, Boolean bool2, String str6) {
        Intrinsics.checkNotNullParameter(availability, "availability");
        Intrinsics.checkNotNullParameter(category, "category");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(title, "title");
        this.availability = availability;
        this.category = category;
        this.description = description;
        this.id = i;
        this.ownerId = ownerId;
        this.price = price;
        this.title = title;
        this.accessKey = str;
        this.buttonTitle = str2;
        this.date = num;
        this.externalId = str3;
        this.isFavorite = bool;
        this.thumbPhoto = str4;
        this.url = str5;
        this.variantsGroupingId = num2;
        this.isMainVariant = bool2;
        this.sku = str6;
    }

    public /* synthetic */ MarketMarketItem(MarketMarketItemAvailability marketMarketItemAvailability, MarketMarketCategory marketMarketCategory, String str, int i, UserId userId, MarketPrice marketPrice, String str2, String str3, String str4, Integer num, String str5, Boolean bool, String str6, String str7, Integer num2, Boolean bool2, String str8, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(marketMarketItemAvailability, marketMarketCategory, str, i, userId, marketPrice, str2, (i2 & 128) != 0 ? null : str3, (i2 & 256) != 0 ? null : str4, (i2 & 512) != 0 ? null : num, (i2 & 1024) != 0 ? null : str5, (i2 & 2048) != 0 ? null : bool, (i2 & 4096) != 0 ? null : str6, (i2 & 8192) != 0 ? null : str7, (i2 & 16384) != 0 ? null : num2, (32768 & i2) != 0 ? null : bool2, (i2 & 65536) != 0 ? null : str8);
    }

    public final MarketMarketItemAvailability getAvailability() {
        return this.availability;
    }

    public final MarketMarketCategory getCategory() {
        return this.category;
    }

    public final String getDescription() {
        return this.description;
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final MarketPrice getPrice() {
        return this.price;
    }

    public final String getTitle() {
        return this.title;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final String getButtonTitle() {
        return this.buttonTitle;
    }

    public final Integer getDate() {
        return this.date;
    }

    public final String getExternalId() {
        return this.externalId;
    }

    public final Boolean isFavorite() {
        return this.isFavorite;
    }

    public final String getThumbPhoto() {
        return this.thumbPhoto;
    }

    public final String getUrl() {
        return this.url;
    }

    public final Integer getVariantsGroupingId() {
        return this.variantsGroupingId;
    }

    public final Boolean isMainVariant() {
        return this.isMainVariant;
    }

    public final String getSku() {
        return this.sku;
    }
}
