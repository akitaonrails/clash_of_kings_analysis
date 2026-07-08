package com.vk.sdk.api.classifieds.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseGeoCoordinates;
import com.vk.sdk.api.base.dto.BaseImage;
import com.vk.sdk.api.base.dto.BaseLinkButton;
import com.vk.sdk.api.base.dto.BaseLinkProductStatus;
import com.vk.sdk.api.market.dto.MarketPrice;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: ClassifiedsYoulaItemExtended.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000j\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\bA\b\u0086\b\u0018\u00002\u00020\u0001B\u0099\u0002\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0006\u0012\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\u0010\b\u0002\u0010\"\u001a\n\u0012\u0004\u0012\u00020#\u0018\u00010\u0010\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%¢\u0006\u0002\u0010&J\u0010\u0010J\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u0011\u0010K\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u0010HÆ\u0003J\u000b\u0010L\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010M\u001a\u0004\u0018\u00010\u0014HÆ\u0003J\u000b\u0010N\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010O\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u000b\u0010P\u001a\u0004\u0018\u00010\u0019HÆ\u0003J\u000b\u0010Q\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010R\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\u001dHÆ\u0003J\u000b\u0010T\u001a\u0004\u0018\u00010\u001fHÆ\u0003J\u0010\u0010U\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u0010\u0010V\u001a\u0004\u0018\u00010!HÆ\u0003¢\u0006\u0002\u00108J\u0011\u0010W\u001a\n\u0012\u0004\u0012\u00020#\u0018\u00010\u0010HÆ\u0003J\u000b\u0010X\u001a\u0004\u0018\u00010%HÆ\u0003J\u000b\u0010Y\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010Z\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010[\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u000b\u0010\\\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010]\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u0010^\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010_\u001a\u0004\u0018\u00010\u0006HÆ\u0003J¢\u0002\u0010`\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00062\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u00102\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00192\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\u0010\b\u0002\u0010\"\u001a\n\u0012\u0004\u0012\u00020#\u0018\u00010\u00102\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%HÆ\u0001¢\u0006\u0002\u0010aJ\u0013\u0010b\u001a\u00020!2\b\u0010c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010d\u001a\u00020\u0003HÖ\u0001J\t\u0010e\u001a\u00020\u0006HÖ\u0001R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u0018\u0010\u0018\u001a\u0004\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010*R\u0018\u0010\n\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010(R\u0018\u0010\u0013\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010(R\u0018\u0010\r\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u0010(R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\b0\u00101R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u0010(R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\b6\u00101R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\b7\u00101R\u001a\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00109\u001a\u0004\b \u00108R\u0018\u0010\u001e\u001a\u0004\u0018\u00010\u001f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b:\u0010;R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u0010=R\u0018\u0010$\u001a\u0004\u0018\u00010%8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b>\u0010?R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b@\u0010(R\u001e\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010BR\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u001d8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010FR\u001e\u0010\"\u001a\n\u0012\u0004\u0012\u00020#\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bG\u0010BR\u0018\u0010\u001b\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bH\u0010(R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bI\u0010(¨\u0006f"}, d2 = {"Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemExtended;", "", "internalOwnerId", "", "internalId", "description", "", "geo", "Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;", "distance", "city", "status", "Lcom/vk/sdk/api/base/dto/BaseLinkProductStatus;", "detailsUrl", "actionUrl", "photos", "", "Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemPhoto;", "photoTotalCountDescription", "commercialProfileButton", "Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "id", "ownerId", "Lcom/vk/dto/common/id/UserId;", "author", "Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemVkAuthor;", "youlaOwnerName", "title", FirebaseAnalytics.Param.PRICE, "Lcom/vk/sdk/api/market/dto/MarketPrice;", "onClickOptions", "Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemOnClickOptions;", "isFavorite", "", "thumb", "Lcom/vk/sdk/api/base/dto/BaseImage;", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkProductStatus;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemVkAuthor;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketPrice;Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemOnClickOptions;Ljava/lang/Boolean;Ljava/util/List;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;)V", "getActionUrl", "()Ljava/lang/String;", "getAuthor", "()Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemVkAuthor;", "getCity", "getCommercialProfileButton", "()Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "getDescription", "getDetailsUrl", "getDistance", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getGeo", "()Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;", "getId", "getInternalId", "getInternalOwnerId", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getOnClickOptions", "()Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemOnClickOptions;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPhotoTotalCountDescription", "getPhotos", "()Ljava/util/List;", "getPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getStatus", "()Lcom/vk/sdk/api/base/dto/BaseLinkProductStatus;", "getThumb", "getTitle", "getYoulaOwnerName", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkProductStatus;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemVkAuthor;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketPrice;Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemOnClickOptions;Ljava/lang/Boolean;Ljava/util/List;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;)Lcom/vk/sdk/api/classifieds/dto/ClassifiedsYoulaItemExtended;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class ClassifiedsYoulaItemExtended {

    @SerializedName("action_url")
    private final String actionUrl;

    @SerializedName("author")
    private final ClassifiedsYoulaItemVkAuthor author;

    @SerializedName("city")
    private final String city;

    @SerializedName("commercial_profile_button")
    private final BaseLinkButton commercialProfileButton;

    @SerializedName("description")
    private final String description;

    @SerializedName("details_url")
    private final String detailsUrl;

    @SerializedName("distance")
    private final Integer distance;

    @SerializedName("geo")
    private final BaseGeoCoordinates geo;

    @SerializedName("id")
    private final String id;

    @SerializedName("internal_id")
    private final Integer internalId;

    @SerializedName("internal_owner_id")
    private final Integer internalOwnerId;

    @SerializedName("is_favorite")
    private final Boolean isFavorite;

    @SerializedName("on_click_options")
    private final ClassifiedsYoulaItemOnClickOptions onClickOptions;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("photo_total_count_description")
    private final String photoTotalCountDescription;

    @SerializedName("photos")
    private final List<ClassifiedsYoulaItemPhoto> photos;

    @SerializedName(FirebaseAnalytics.Param.PRICE)
    private final MarketPrice price;

    @SerializedName("status")
    private final BaseLinkProductStatus status;

    @SerializedName("thumb")
    private final List<BaseImage> thumb;

    @SerializedName("title")
    private final String title;

    @SerializedName("youla_owner_name")
    private final String youlaOwnerName;

    public ClassifiedsYoulaItemExtended() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 4194303, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getInternalOwnerId() {
        return this.internalOwnerId;
    }

    public final List<ClassifiedsYoulaItemPhoto> component10() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getPhotoTotalCountDescription() {
        return this.photoTotalCountDescription;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseLinkButton getCommercialProfileButton() {
        return this.commercialProfileButton;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final ClassifiedsYoulaItemVkAuthor getAuthor() {
        return this.author;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final String getYoulaOwnerName() {
        return this.youlaOwnerName;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final MarketPrice getPrice() {
        return this.price;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final ClassifiedsYoulaItemOnClickOptions getOnClickOptions() {
        return this.onClickOptions;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getInternalId() {
        return this.internalId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Boolean getIsFavorite() {
        return this.isFavorite;
    }

    public final List<BaseImage> component21() {
        return this.thumb;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseGeoCoordinates getGeo() {
        return this.geo;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getDistance() {
        return this.distance;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getCity() {
        return this.city;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseLinkProductStatus getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getDetailsUrl() {
        return this.detailsUrl;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getActionUrl() {
        return this.actionUrl;
    }

    public final ClassifiedsYoulaItemExtended copy(Integer internalOwnerId, Integer internalId, String description, BaseGeoCoordinates geo, Integer distance, String city, BaseLinkProductStatus status, String detailsUrl, String actionUrl, List<ClassifiedsYoulaItemPhoto> photos, String photoTotalCountDescription, BaseLinkButton commercialProfileButton, String id, UserId ownerId, ClassifiedsYoulaItemVkAuthor author, String youlaOwnerName, String title, MarketPrice price, ClassifiedsYoulaItemOnClickOptions onClickOptions, Boolean isFavorite, List<BaseImage> thumb, PhotosPhoto photo) {
        return new ClassifiedsYoulaItemExtended(internalOwnerId, internalId, description, geo, distance, city, status, detailsUrl, actionUrl, photos, photoTotalCountDescription, commercialProfileButton, id, ownerId, author, youlaOwnerName, title, price, onClickOptions, isFavorite, thumb, photo);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof ClassifiedsYoulaItemExtended)) {
            return false;
        }
        ClassifiedsYoulaItemExtended classifiedsYoulaItemExtended = (ClassifiedsYoulaItemExtended) other;
        return Intrinsics.areEqual(this.internalOwnerId, classifiedsYoulaItemExtended.internalOwnerId) && Intrinsics.areEqual(this.internalId, classifiedsYoulaItemExtended.internalId) && Intrinsics.areEqual(this.description, classifiedsYoulaItemExtended.description) && Intrinsics.areEqual(this.geo, classifiedsYoulaItemExtended.geo) && Intrinsics.areEqual(this.distance, classifiedsYoulaItemExtended.distance) && Intrinsics.areEqual(this.city, classifiedsYoulaItemExtended.city) && this.status == classifiedsYoulaItemExtended.status && Intrinsics.areEqual(this.detailsUrl, classifiedsYoulaItemExtended.detailsUrl) && Intrinsics.areEqual(this.actionUrl, classifiedsYoulaItemExtended.actionUrl) && Intrinsics.areEqual(this.photos, classifiedsYoulaItemExtended.photos) && Intrinsics.areEqual(this.photoTotalCountDescription, classifiedsYoulaItemExtended.photoTotalCountDescription) && Intrinsics.areEqual(this.commercialProfileButton, classifiedsYoulaItemExtended.commercialProfileButton) && Intrinsics.areEqual(this.id, classifiedsYoulaItemExtended.id) && Intrinsics.areEqual(this.ownerId, classifiedsYoulaItemExtended.ownerId) && Intrinsics.areEqual(this.author, classifiedsYoulaItemExtended.author) && Intrinsics.areEqual(this.youlaOwnerName, classifiedsYoulaItemExtended.youlaOwnerName) && Intrinsics.areEqual(this.title, classifiedsYoulaItemExtended.title) && Intrinsics.areEqual(this.price, classifiedsYoulaItemExtended.price) && Intrinsics.areEqual(this.onClickOptions, classifiedsYoulaItemExtended.onClickOptions) && Intrinsics.areEqual(this.isFavorite, classifiedsYoulaItemExtended.isFavorite) && Intrinsics.areEqual(this.thumb, classifiedsYoulaItemExtended.thumb) && Intrinsics.areEqual(this.photo, classifiedsYoulaItemExtended.photo);
    }

    public int hashCode() {
        Integer num = this.internalOwnerId;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.internalId;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        String str = this.description;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        BaseGeoCoordinates baseGeoCoordinates = this.geo;
        int iHashCode4 = (iHashCode3 + (baseGeoCoordinates == null ? 0 : baseGeoCoordinates.hashCode())) * 31;
        Integer num3 = this.distance;
        int iHashCode5 = (iHashCode4 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str2 = this.city;
        int iHashCode6 = (iHashCode5 + (str2 == null ? 0 : str2.hashCode())) * 31;
        BaseLinkProductStatus baseLinkProductStatus = this.status;
        int iHashCode7 = (iHashCode6 + (baseLinkProductStatus == null ? 0 : baseLinkProductStatus.hashCode())) * 31;
        String str3 = this.detailsUrl;
        int iHashCode8 = (iHashCode7 + (str3 == null ? 0 : str3.hashCode())) * 31;
        String str4 = this.actionUrl;
        int iHashCode9 = (iHashCode8 + (str4 == null ? 0 : str4.hashCode())) * 31;
        List<ClassifiedsYoulaItemPhoto> list = this.photos;
        int iHashCode10 = (iHashCode9 + (list == null ? 0 : list.hashCode())) * 31;
        String str5 = this.photoTotalCountDescription;
        int iHashCode11 = (iHashCode10 + (str5 == null ? 0 : str5.hashCode())) * 31;
        BaseLinkButton baseLinkButton = this.commercialProfileButton;
        int iHashCode12 = (iHashCode11 + (baseLinkButton == null ? 0 : baseLinkButton.hashCode())) * 31;
        String str6 = this.id;
        int iHashCode13 = (iHashCode12 + (str6 == null ? 0 : str6.hashCode())) * 31;
        UserId userId = this.ownerId;
        int iHashCode14 = (iHashCode13 + (userId == null ? 0 : userId.hashCode())) * 31;
        ClassifiedsYoulaItemVkAuthor classifiedsYoulaItemVkAuthor = this.author;
        int iHashCode15 = (iHashCode14 + (classifiedsYoulaItemVkAuthor == null ? 0 : classifiedsYoulaItemVkAuthor.hashCode())) * 31;
        String str7 = this.youlaOwnerName;
        int iHashCode16 = (iHashCode15 + (str7 == null ? 0 : str7.hashCode())) * 31;
        String str8 = this.title;
        int iHashCode17 = (iHashCode16 + (str8 == null ? 0 : str8.hashCode())) * 31;
        MarketPrice marketPrice = this.price;
        int iHashCode18 = (iHashCode17 + (marketPrice == null ? 0 : marketPrice.hashCode())) * 31;
        ClassifiedsYoulaItemOnClickOptions classifiedsYoulaItemOnClickOptions = this.onClickOptions;
        int iHashCode19 = (iHashCode18 + (classifiedsYoulaItemOnClickOptions == null ? 0 : classifiedsYoulaItemOnClickOptions.hashCode())) * 31;
        Boolean bool = this.isFavorite;
        int iHashCode20 = (iHashCode19 + (bool == null ? 0 : bool.hashCode())) * 31;
        List<BaseImage> list2 = this.thumb;
        int iHashCode21 = (iHashCode20 + (list2 == null ? 0 : list2.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        return iHashCode21 + (photosPhoto != null ? photosPhoto.hashCode() : 0);
    }

    public String toString() {
        return "ClassifiedsYoulaItemExtended(internalOwnerId=" + this.internalOwnerId + ", internalId=" + this.internalId + ", description=" + this.description + ", geo=" + this.geo + ", distance=" + this.distance + ", city=" + this.city + ", status=" + this.status + ", detailsUrl=" + this.detailsUrl + ", actionUrl=" + this.actionUrl + ", photos=" + this.photos + ", photoTotalCountDescription=" + this.photoTotalCountDescription + ", commercialProfileButton=" + this.commercialProfileButton + ", id=" + this.id + ", ownerId=" + this.ownerId + ", author=" + this.author + ", youlaOwnerName=" + this.youlaOwnerName + ", title=" + this.title + ", price=" + this.price + ", onClickOptions=" + this.onClickOptions + ", isFavorite=" + this.isFavorite + ", thumb=" + this.thumb + ", photo=" + this.photo + ')';
    }

    public ClassifiedsYoulaItemExtended(Integer num, Integer num2, String str, BaseGeoCoordinates baseGeoCoordinates, Integer num3, String str2, BaseLinkProductStatus baseLinkProductStatus, String str3, String str4, List<ClassifiedsYoulaItemPhoto> list, String str5, BaseLinkButton baseLinkButton, String str6, UserId userId, ClassifiedsYoulaItemVkAuthor classifiedsYoulaItemVkAuthor, String str7, String str8, MarketPrice marketPrice, ClassifiedsYoulaItemOnClickOptions classifiedsYoulaItemOnClickOptions, Boolean bool, List<BaseImage> list2, PhotosPhoto photosPhoto) {
        this.internalOwnerId = num;
        this.internalId = num2;
        this.description = str;
        this.geo = baseGeoCoordinates;
        this.distance = num3;
        this.city = str2;
        this.status = baseLinkProductStatus;
        this.detailsUrl = str3;
        this.actionUrl = str4;
        this.photos = list;
        this.photoTotalCountDescription = str5;
        this.commercialProfileButton = baseLinkButton;
        this.id = str6;
        this.ownerId = userId;
        this.author = classifiedsYoulaItemVkAuthor;
        this.youlaOwnerName = str7;
        this.title = str8;
        this.price = marketPrice;
        this.onClickOptions = classifiedsYoulaItemOnClickOptions;
        this.isFavorite = bool;
        this.thumb = list2;
        this.photo = photosPhoto;
    }

    public /* synthetic */ ClassifiedsYoulaItemExtended(Integer num, Integer num2, String str, BaseGeoCoordinates baseGeoCoordinates, Integer num3, String str2, BaseLinkProductStatus baseLinkProductStatus, String str3, String str4, List list, String str5, BaseLinkButton baseLinkButton, String str6, UserId userId, ClassifiedsYoulaItemVkAuthor classifiedsYoulaItemVkAuthor, String str7, String str8, MarketPrice marketPrice, ClassifiedsYoulaItemOnClickOptions classifiedsYoulaItemOnClickOptions, Boolean bool, List list2, PhotosPhoto photosPhoto, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : baseGeoCoordinates, (i & 16) != 0 ? null : num3, (i & 32) != 0 ? null : str2, (i & 64) != 0 ? null : baseLinkProductStatus, (i & 128) != 0 ? null : str3, (i & 256) != 0 ? null : str4, (i & 512) != 0 ? null : list, (i & 1024) != 0 ? null : str5, (i & 2048) != 0 ? null : baseLinkButton, (i & 4096) != 0 ? null : str6, (i & 8192) != 0 ? null : userId, (i & 16384) != 0 ? null : classifiedsYoulaItemVkAuthor, (i & 32768) != 0 ? null : str7, (i & 65536) != 0 ? null : str8, (i & 131072) != 0 ? null : marketPrice, (i & 262144) != 0 ? null : classifiedsYoulaItemOnClickOptions, (i & 524288) != 0 ? null : bool, (i & 1048576) != 0 ? null : list2, (i & 2097152) != 0 ? null : photosPhoto);
    }

    public final Integer getInternalOwnerId() {
        return this.internalOwnerId;
    }

    public final Integer getInternalId() {
        return this.internalId;
    }

    public final String getDescription() {
        return this.description;
    }

    public final BaseGeoCoordinates getGeo() {
        return this.geo;
    }

    public final Integer getDistance() {
        return this.distance;
    }

    public final String getCity() {
        return this.city;
    }

    public final BaseLinkProductStatus getStatus() {
        return this.status;
    }

    public final String getDetailsUrl() {
        return this.detailsUrl;
    }

    public final String getActionUrl() {
        return this.actionUrl;
    }

    public final List<ClassifiedsYoulaItemPhoto> getPhotos() {
        return this.photos;
    }

    public final String getPhotoTotalCountDescription() {
        return this.photoTotalCountDescription;
    }

    public final BaseLinkButton getCommercialProfileButton() {
        return this.commercialProfileButton;
    }

    public final String getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final ClassifiedsYoulaItemVkAuthor getAuthor() {
        return this.author;
    }

    public final String getYoulaOwnerName() {
        return this.youlaOwnerName;
    }

    public final String getTitle() {
        return this.title;
    }

    public final MarketPrice getPrice() {
        return this.price;
    }

    public final ClassifiedsYoulaItemOnClickOptions getOnClickOptions() {
        return this.onClickOptions;
    }

    public final Boolean isFavorite() {
        return this.isFavorite;
    }

    public final List<BaseImage> getThumb() {
        return this.thumb;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }
}
