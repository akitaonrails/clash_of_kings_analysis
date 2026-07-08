package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseLikes;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.base.dto.BaseRepostsInfo;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketMarketItemFull.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000b\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\bP\b\u0086\b\u0018\u00002\u00020\u0001BÕ\u0002\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0004\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0004\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0004\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u0004\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\u0004\u0012\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\u001f\u0012\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0013¢\u0006\u0002\u0010*J\u0011\u0010R\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010T\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010U\u001a\u0004\u0018\u00010\u0016HÆ\u0003J\u000b\u0010V\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010W\u001a\u0004\u0018\u00010\u0019HÆ\u0003J\u0010\u0010X\u001a\u0004\u0018\u00010\u0004HÆ\u0003¢\u0006\u0002\u0010:J\u000b\u0010Y\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010Z\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u0010\u0010[\u001a\u0004\u0018\u00010\u0004HÆ\u0003¢\u0006\u0002\u0010:J\u0010\u0010\\\u001a\u0004\u0018\u00010\u001fHÆ\u0003¢\u0006\u0002\u0010?J\u0011\u0010]\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003HÆ\u0003J\u000b\u0010^\u001a\u0004\u0018\u00010!HÆ\u0003J\u000b\u0010_\u001a\u0004\u0018\u00010#HÆ\u0003J\u000b\u0010`\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010a\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010b\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u0010\u0010c\u001a\u0004\u0018\u00010\u0004HÆ\u0003¢\u0006\u0002\u0010:J\u0010\u0010d\u001a\u0004\u0018\u00010\u001fHÆ\u0003¢\u0006\u0002\u0010?J\u000b\u0010e\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010f\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010g\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010h\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010i\u001a\u0004\u0018\u00010\rHÆ\u0003J\u0010\u0010j\u001a\u0004\u0018\u00010\u0004HÆ\u0003¢\u0006\u0002\u0010:J\u0010\u0010k\u001a\u0004\u0018\u00010\u0004HÆ\u0003¢\u0006\u0002\u0010:J\u000b\u0010l\u001a\u0004\u0018\u00010\u0011HÆ\u0003JÞ\u0002\u0010m\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00042\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00042\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00192\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00042\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u00042\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#2\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\u00042\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\u001f2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0013HÆ\u0001¢\u0006\u0002\u0010nJ\u0013\u0010o\u001a\u00020\u001f2\b\u0010p\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010q\u001a\u00020\u0004HÖ\u0001J\t\u0010r\u001a\u00020\u0013HÖ\u0001R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010.R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u00100R\u0018\u0010\u0017\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u0010,R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u00103R\u0018\u0010\t\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u00103R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u00106R\u0018\u0010\u0018\u001a\u0004\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00108R\u001a\u0010\u001a\u001a\u0004\u0018\u00010\u00048\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010;\u001a\u0004\b9\u0010:R\u0018\u0010\u001b\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u0010,R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010,R\u001a\u0010\u001d\u001a\u0004\u0018\u00010\u00048\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010;\u001a\u0004\b>\u0010:R\u001a\u0010\u001e\u001a\u0004\u0018\u00010\u001f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010@\u001a\u0004\b\u001e\u0010?R\u001a\u0010(\u001a\u0004\u0018\u00010\u001f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010@\u001a\u0004\b(\u0010?R\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010BR\u0018\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u001e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010.R\u0018\u0010\"\u001a\u0004\u0018\u00010#8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bF\u0010GR\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bH\u0010IR\u0018\u0010)\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bJ\u0010,R\u0018\u0010$\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010,R\u0018\u0010%\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bL\u0010,R\u0018\u0010&\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bM\u0010,R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bN\u0010,R\u001a\u0010'\u001a\u0004\u0018\u00010\u00048\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010;\u001a\u0004\bO\u0010:R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00048\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010;\u001a\u0004\bP\u0010:R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00048\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010;\u001a\u0004\bQ\u0010:¨\u0006s"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketMarketItemFull;", "", "albumsIds", "", "", "photos", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "canComment", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "canRepost", "likes", "Lcom/vk/sdk/api/base/dto/BaseLikes;", "reposts", "Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "viewsCount", "wishlistItemId", "cancelInfo", "Lcom/vk/sdk/api/base/dto/BaseLink;", "userAgreementInfo", "", "accessKey", "availability", "Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;", "buttonTitle", "category", "Lcom/vk/sdk/api/market/dto/MarketMarketCategory;", "date", "description", "externalId", "id", "isFavorite", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", FirebaseAnalytics.Param.PRICE, "Lcom/vk/sdk/api/market/dto/MarketPrice;", "thumbPhoto", "title", "url", "variantsGroupingId", "isMainVariant", "sku", "(Ljava/util/List;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseLikes;Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseLink;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketMarketCategory;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/String;)V", "getAccessKey", "()Ljava/lang/String;", "getAlbumsIds", "()Ljava/util/List;", "getAvailability", "()Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;", "getButtonTitle", "getCanComment", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCanRepost", "getCancelInfo", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getCategory", "()Lcom/vk/sdk/api/market/dto/MarketMarketCategory;", "getDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDescription", "getExternalId", "getId", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getLikes", "()Lcom/vk/sdk/api/base/dto/BaseLikes;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhotos", "getPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getReposts", "()Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "getSku", "getThumbPhoto", "getTitle", "getUrl", "getUserAgreementInfo", "getVariantsGroupingId", "getViewsCount", "getWishlistItemId", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/util/List;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseLikes;Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseLink;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketMarketItemAvailability;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketMarketCategory;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/String;)Lcom/vk/sdk/api/market/dto/MarketMarketItemFull;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketMarketItemFull {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("albums_ids")
    private final List<Integer> albumsIds;

    @SerializedName("availability")
    private final MarketMarketItemAvailability availability;

    @SerializedName("button_title")
    private final String buttonTitle;

    @SerializedName("can_comment")
    private final BaseBoolInt canComment;

    @SerializedName("can_repost")
    private final BaseBoolInt canRepost;

    @SerializedName("cancel_info")
    private final BaseLink cancelInfo;

    @SerializedName("category")
    private final MarketMarketCategory category;

    @SerializedName("date")
    private final Integer date;

    @SerializedName("description")
    private final String description;

    @SerializedName("external_id")
    private final String externalId;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("is_favorite")
    private final Boolean isFavorite;

    @SerializedName("is_main_variant")
    private final Boolean isMainVariant;

    @SerializedName("likes")
    private final BaseLikes likes;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photos")
    private final List<PhotosPhoto> photos;

    @SerializedName(FirebaseAnalytics.Param.PRICE)
    private final MarketPrice price;

    @SerializedName("reposts")
    private final BaseRepostsInfo reposts;

    @SerializedName("sku")
    private final String sku;

    @SerializedName("thumb_photo")
    private final String thumbPhoto;

    @SerializedName("title")
    private final String title;

    @SerializedName("url")
    private final String url;

    @SerializedName("user_agreement_info")
    private final String userAgreementInfo;

    @SerializedName("variants_grouping_id")
    private final Integer variantsGroupingId;

    @SerializedName("views_count")
    private final Integer viewsCount;

    @SerializedName("wishlist_item_id")
    private final Integer wishlistItemId;

    public MarketMarketItemFull() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 134217727, null);
    }

    public final List<Integer> component1() {
        return this.albumsIds;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getUserAgreementInfo() {
        return this.userAgreementInfo;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final MarketMarketItemAvailability getAvailability() {
        return this.availability;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getButtonTitle() {
        return this.buttonTitle;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final MarketMarketCategory getCategory() {
        return this.category;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getExternalId() {
        return this.externalId;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final Boolean getIsFavorite() {
        return this.isFavorite;
    }

    public final List<PhotosPhoto> component2() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final MarketPrice getPrice() {
        return this.price;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final String getThumbPhoto() {
        return this.thumbPhoto;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final Integer getVariantsGroupingId() {
        return this.variantsGroupingId;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final Boolean getIsMainVariant() {
        return this.isMainVariant;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final String getSku() {
        return this.sku;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseBoolInt getCanRepost() {
        return this.canRepost;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseLikes getLikes() {
        return this.likes;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseRepostsInfo getReposts() {
        return this.reposts;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getViewsCount() {
        return this.viewsCount;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getWishlistItemId() {
        return this.wishlistItemId;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final BaseLink getCancelInfo() {
        return this.cancelInfo;
    }

    public final MarketMarketItemFull copy(List<Integer> albumsIds, List<PhotosPhoto> photos, BaseBoolInt canComment, BaseBoolInt canRepost, BaseLikes likes, BaseRepostsInfo reposts, Integer viewsCount, Integer wishlistItemId, BaseLink cancelInfo, String userAgreementInfo, String accessKey, MarketMarketItemAvailability availability, String buttonTitle, MarketMarketCategory category, Integer date, String description, String externalId, Integer id, Boolean isFavorite, UserId ownerId, MarketPrice price, String thumbPhoto, String title, String url, Integer variantsGroupingId, Boolean isMainVariant, String sku) {
        return new MarketMarketItemFull(albumsIds, photos, canComment, canRepost, likes, reposts, viewsCount, wishlistItemId, cancelInfo, userAgreementInfo, accessKey, availability, buttonTitle, category, date, description, externalId, id, isFavorite, ownerId, price, thumbPhoto, title, url, variantsGroupingId, isMainVariant, sku);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketMarketItemFull)) {
            return false;
        }
        MarketMarketItemFull marketMarketItemFull = (MarketMarketItemFull) other;
        return Intrinsics.areEqual(this.albumsIds, marketMarketItemFull.albumsIds) && Intrinsics.areEqual(this.photos, marketMarketItemFull.photos) && this.canComment == marketMarketItemFull.canComment && this.canRepost == marketMarketItemFull.canRepost && Intrinsics.areEqual(this.likes, marketMarketItemFull.likes) && Intrinsics.areEqual(this.reposts, marketMarketItemFull.reposts) && Intrinsics.areEqual(this.viewsCount, marketMarketItemFull.viewsCount) && Intrinsics.areEqual(this.wishlistItemId, marketMarketItemFull.wishlistItemId) && Intrinsics.areEqual(this.cancelInfo, marketMarketItemFull.cancelInfo) && Intrinsics.areEqual(this.userAgreementInfo, marketMarketItemFull.userAgreementInfo) && Intrinsics.areEqual(this.accessKey, marketMarketItemFull.accessKey) && this.availability == marketMarketItemFull.availability && Intrinsics.areEqual(this.buttonTitle, marketMarketItemFull.buttonTitle) && Intrinsics.areEqual(this.category, marketMarketItemFull.category) && Intrinsics.areEqual(this.date, marketMarketItemFull.date) && Intrinsics.areEqual(this.description, marketMarketItemFull.description) && Intrinsics.areEqual(this.externalId, marketMarketItemFull.externalId) && Intrinsics.areEqual(this.id, marketMarketItemFull.id) && Intrinsics.areEqual(this.isFavorite, marketMarketItemFull.isFavorite) && Intrinsics.areEqual(this.ownerId, marketMarketItemFull.ownerId) && Intrinsics.areEqual(this.price, marketMarketItemFull.price) && Intrinsics.areEqual(this.thumbPhoto, marketMarketItemFull.thumbPhoto) && Intrinsics.areEqual(this.title, marketMarketItemFull.title) && Intrinsics.areEqual(this.url, marketMarketItemFull.url) && Intrinsics.areEqual(this.variantsGroupingId, marketMarketItemFull.variantsGroupingId) && Intrinsics.areEqual(this.isMainVariant, marketMarketItemFull.isMainVariant) && Intrinsics.areEqual(this.sku, marketMarketItemFull.sku);
    }

    public int hashCode() {
        List<Integer> list = this.albumsIds;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        List<PhotosPhoto> list2 = this.photos;
        int iHashCode2 = (iHashCode + (list2 == null ? 0 : list2.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.canComment;
        int iHashCode3 = (iHashCode2 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.canRepost;
        int iHashCode4 = (iHashCode3 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        BaseLikes baseLikes = this.likes;
        int iHashCode5 = (iHashCode4 + (baseLikes == null ? 0 : baseLikes.hashCode())) * 31;
        BaseRepostsInfo baseRepostsInfo = this.reposts;
        int iHashCode6 = (iHashCode5 + (baseRepostsInfo == null ? 0 : baseRepostsInfo.hashCode())) * 31;
        Integer num = this.viewsCount;
        int iHashCode7 = (iHashCode6 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.wishlistItemId;
        int iHashCode8 = (iHashCode7 + (num2 == null ? 0 : num2.hashCode())) * 31;
        BaseLink baseLink = this.cancelInfo;
        int iHashCode9 = (iHashCode8 + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        String str = this.userAgreementInfo;
        int iHashCode10 = (iHashCode9 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.accessKey;
        int iHashCode11 = (iHashCode10 + (str2 == null ? 0 : str2.hashCode())) * 31;
        MarketMarketItemAvailability marketMarketItemAvailability = this.availability;
        int iHashCode12 = (iHashCode11 + (marketMarketItemAvailability == null ? 0 : marketMarketItemAvailability.hashCode())) * 31;
        String str3 = this.buttonTitle;
        int iHashCode13 = (iHashCode12 + (str3 == null ? 0 : str3.hashCode())) * 31;
        MarketMarketCategory marketMarketCategory = this.category;
        int iHashCode14 = (iHashCode13 + (marketMarketCategory == null ? 0 : marketMarketCategory.hashCode())) * 31;
        Integer num3 = this.date;
        int iHashCode15 = (iHashCode14 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str4 = this.description;
        int iHashCode16 = (iHashCode15 + (str4 == null ? 0 : str4.hashCode())) * 31;
        String str5 = this.externalId;
        int iHashCode17 = (iHashCode16 + (str5 == null ? 0 : str5.hashCode())) * 31;
        Integer num4 = this.id;
        int iHashCode18 = (iHashCode17 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Boolean bool = this.isFavorite;
        int iHashCode19 = (iHashCode18 + (bool == null ? 0 : bool.hashCode())) * 31;
        UserId userId = this.ownerId;
        int iHashCode20 = (iHashCode19 + (userId == null ? 0 : userId.hashCode())) * 31;
        MarketPrice marketPrice = this.price;
        int iHashCode21 = (iHashCode20 + (marketPrice == null ? 0 : marketPrice.hashCode())) * 31;
        String str6 = this.thumbPhoto;
        int iHashCode22 = (iHashCode21 + (str6 == null ? 0 : str6.hashCode())) * 31;
        String str7 = this.title;
        int iHashCode23 = (iHashCode22 + (str7 == null ? 0 : str7.hashCode())) * 31;
        String str8 = this.url;
        int iHashCode24 = (iHashCode23 + (str8 == null ? 0 : str8.hashCode())) * 31;
        Integer num5 = this.variantsGroupingId;
        int iHashCode25 = (iHashCode24 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Boolean bool2 = this.isMainVariant;
        int iHashCode26 = (iHashCode25 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        String str9 = this.sku;
        return iHashCode26 + (str9 != null ? str9.hashCode() : 0);
    }

    public String toString() {
        return "MarketMarketItemFull(albumsIds=" + this.albumsIds + ", photos=" + this.photos + ", canComment=" + this.canComment + ", canRepost=" + this.canRepost + ", likes=" + this.likes + ", reposts=" + this.reposts + ", viewsCount=" + this.viewsCount + ", wishlistItemId=" + this.wishlistItemId + ", cancelInfo=" + this.cancelInfo + ", userAgreementInfo=" + this.userAgreementInfo + ", accessKey=" + this.accessKey + ", availability=" + this.availability + ", buttonTitle=" + this.buttonTitle + ", category=" + this.category + ", date=" + this.date + ", description=" + this.description + ", externalId=" + this.externalId + ", id=" + this.id + ", isFavorite=" + this.isFavorite + ", ownerId=" + this.ownerId + ", price=" + this.price + ", thumbPhoto=" + this.thumbPhoto + ", title=" + this.title + ", url=" + this.url + ", variantsGroupingId=" + this.variantsGroupingId + ", isMainVariant=" + this.isMainVariant + ", sku=" + this.sku + ')';
    }

    public MarketMarketItemFull(List<Integer> list, List<PhotosPhoto> list2, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseLikes baseLikes, BaseRepostsInfo baseRepostsInfo, Integer num, Integer num2, BaseLink baseLink, String str, String str2, MarketMarketItemAvailability marketMarketItemAvailability, String str3, MarketMarketCategory marketMarketCategory, Integer num3, String str4, String str5, Integer num4, Boolean bool, UserId userId, MarketPrice marketPrice, String str6, String str7, String str8, Integer num5, Boolean bool2, String str9) {
        this.albumsIds = list;
        this.photos = list2;
        this.canComment = baseBoolInt;
        this.canRepost = baseBoolInt2;
        this.likes = baseLikes;
        this.reposts = baseRepostsInfo;
        this.viewsCount = num;
        this.wishlistItemId = num2;
        this.cancelInfo = baseLink;
        this.userAgreementInfo = str;
        this.accessKey = str2;
        this.availability = marketMarketItemAvailability;
        this.buttonTitle = str3;
        this.category = marketMarketCategory;
        this.date = num3;
        this.description = str4;
        this.externalId = str5;
        this.id = num4;
        this.isFavorite = bool;
        this.ownerId = userId;
        this.price = marketPrice;
        this.thumbPhoto = str6;
        this.title = str7;
        this.url = str8;
        this.variantsGroupingId = num5;
        this.isMainVariant = bool2;
        this.sku = str9;
    }

    public /* synthetic */ MarketMarketItemFull(List list, List list2, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseLikes baseLikes, BaseRepostsInfo baseRepostsInfo, Integer num, Integer num2, BaseLink baseLink, String str, String str2, MarketMarketItemAvailability marketMarketItemAvailability, String str3, MarketMarketCategory marketMarketCategory, Integer num3, String str4, String str5, Integer num4, Boolean bool, UserId userId, MarketPrice marketPrice, String str6, String str7, String str8, Integer num5, Boolean bool2, String str9, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : list2, (i & 4) != 0 ? null : baseBoolInt, (i & 8) != 0 ? null : baseBoolInt2, (i & 16) != 0 ? null : baseLikes, (i & 32) != 0 ? null : baseRepostsInfo, (i & 64) != 0 ? null : num, (i & 128) != 0 ? null : num2, (i & 256) != 0 ? null : baseLink, (i & 512) != 0 ? null : str, (i & 1024) != 0 ? null : str2, (i & 2048) != 0 ? null : marketMarketItemAvailability, (i & 4096) != 0 ? null : str3, (i & 8192) != 0 ? null : marketMarketCategory, (i & 16384) != 0 ? null : num3, (i & 32768) != 0 ? null : str4, (i & 65536) != 0 ? null : str5, (i & 131072) != 0 ? null : num4, (i & 262144) != 0 ? null : bool, (i & 524288) != 0 ? null : userId, (i & 1048576) != 0 ? null : marketPrice, (i & 2097152) != 0 ? null : str6, (i & 4194304) != 0 ? null : str7, (i & 8388608) != 0 ? null : str8, (i & 16777216) != 0 ? null : num5, (i & 33554432) != 0 ? null : bool2, (i & 67108864) != 0 ? null : str9);
    }

    public final List<Integer> getAlbumsIds() {
        return this.albumsIds;
    }

    public final List<PhotosPhoto> getPhotos() {
        return this.photos;
    }

    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    public final BaseBoolInt getCanRepost() {
        return this.canRepost;
    }

    public final BaseLikes getLikes() {
        return this.likes;
    }

    public final BaseRepostsInfo getReposts() {
        return this.reposts;
    }

    public final Integer getViewsCount() {
        return this.viewsCount;
    }

    public final Integer getWishlistItemId() {
        return this.wishlistItemId;
    }

    public final BaseLink getCancelInfo() {
        return this.cancelInfo;
    }

    public final String getUserAgreementInfo() {
        return this.userAgreementInfo;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final MarketMarketItemAvailability getAvailability() {
        return this.availability;
    }

    public final String getButtonTitle() {
        return this.buttonTitle;
    }

    public final MarketMarketCategory getCategory() {
        return this.category;
    }

    public final Integer getDate() {
        return this.date;
    }

    public final String getDescription() {
        return this.description;
    }

    public final String getExternalId() {
        return this.externalId;
    }

    public final Integer getId() {
        return this.id;
    }

    public final Boolean isFavorite() {
        return this.isFavorite;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final MarketPrice getPrice() {
        return this.price;
    }

    public final String getThumbPhoto() {
        return this.thumbPhoto;
    }

    public final String getTitle() {
        return this.title;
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
