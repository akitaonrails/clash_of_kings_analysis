package com.vk.sdk.api.aliexpress.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseLinkButton;
import com.vk.sdk.api.market.dto.MarketPrice;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AliexpressCarouselItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u001f\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001Bq\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\u0006\u0010\n\u001a\u00020\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011¢\u0006\u0002\u0010\u0012J\t\u0010\"\u001a\u00020\u0003HÆ\u0003J\u000b\u0010#\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010$\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\t\u0010%\u001a\u00020\u0003HÆ\u0003J\t\u0010&\u001a\u00020\u0006HÆ\u0003J\t\u0010'\u001a\u00020\bHÆ\u0003J\t\u0010(\u001a\u00020\u0003HÆ\u0003J\t\u0010)\u001a\u00020\u000bHÆ\u0003J\u000b\u0010*\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010+\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010,\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0081\u0001\u0010-\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\u00032\b\b\u0002\u0010\n\u001a\u00020\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011HÆ\u0001J\u0013\u0010.\u001a\u00020\b2\b\u0010/\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00100\u001a\u000201HÖ\u0001J\t\u00102\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014R\u0018\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0016\u0010\n\u001a\u00020\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0014R\u0018\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0016R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0016R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\u001aR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u0016R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010\u0016R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\u0016¨\u00063"}, d2 = {"Lcom/vk/sdk/api/aliexpress/dto/AliexpressCarouselItem;", "", "id", "", "title", FirebaseAnalytics.Param.PRICE, "Lcom/vk/sdk/api/market/dto/MarketPrice;", "isFavorite", "", "url", "detailsButton", "Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "discountText", "deliveryDateText", "label", "actionButton", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "(Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/market/dto/MarketPrice;ZLjava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;)V", "getActionButton", "()Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "getDeliveryDateText", "()Ljava/lang/String;", "getDetailsButton", "getDiscountText", "getId", "()Z", "getLabel", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getTitle", "getUrl", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "equals", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AliexpressCarouselItem {

    @SerializedName("action_button")
    private final BaseLinkButton actionButton;

    @SerializedName("delivery_date_text")
    private final String deliveryDateText;

    @SerializedName("details_button")
    private final BaseLinkButton detailsButton;

    @SerializedName("discount_text")
    private final String discountText;

    @SerializedName("id")
    private final String id;

    @SerializedName("is_favorite")
    private final boolean isFavorite;

    @SerializedName("label")
    private final String label;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName(FirebaseAnalytics.Param.PRICE)
    private final MarketPrice price;

    @SerializedName("title")
    private final String title;

    @SerializedName("url")
    private final String url;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final BaseLinkButton getActionButton() {
        return this.actionButton;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final MarketPrice getPrice() {
        return this.price;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final boolean getIsFavorite() {
        return this.isFavorite;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseLinkButton getDetailsButton() {
        return this.detailsButton;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getDiscountText() {
        return this.discountText;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getDeliveryDateText() {
        return this.deliveryDateText;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getLabel() {
        return this.label;
    }

    public final AliexpressCarouselItem copy(String id, String title, MarketPrice price, boolean isFavorite, String url, BaseLinkButton detailsButton, String discountText, String deliveryDateText, String label, BaseLinkButton actionButton, PhotosPhoto photo) {
        Intrinsics.checkNotNullParameter(id, "id");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(detailsButton, "detailsButton");
        return new AliexpressCarouselItem(id, title, price, isFavorite, url, detailsButton, discountText, deliveryDateText, label, actionButton, photo);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AliexpressCarouselItem)) {
            return false;
        }
        AliexpressCarouselItem aliexpressCarouselItem = (AliexpressCarouselItem) other;
        return Intrinsics.areEqual(this.id, aliexpressCarouselItem.id) && Intrinsics.areEqual(this.title, aliexpressCarouselItem.title) && Intrinsics.areEqual(this.price, aliexpressCarouselItem.price) && this.isFavorite == aliexpressCarouselItem.isFavorite && Intrinsics.areEqual(this.url, aliexpressCarouselItem.url) && Intrinsics.areEqual(this.detailsButton, aliexpressCarouselItem.detailsButton) && Intrinsics.areEqual(this.discountText, aliexpressCarouselItem.discountText) && Intrinsics.areEqual(this.deliveryDateText, aliexpressCarouselItem.deliveryDateText) && Intrinsics.areEqual(this.label, aliexpressCarouselItem.label) && Intrinsics.areEqual(this.actionButton, aliexpressCarouselItem.actionButton) && Intrinsics.areEqual(this.photo, aliexpressCarouselItem.photo);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v27 */
    /* JADX WARN: Type inference failed for: r1v28 */
    /* JADX WARN: Type inference failed for: r1v5, types: [int] */
    public int hashCode() {
        int iHashCode = ((((this.id.hashCode() * 31) + this.title.hashCode()) * 31) + this.price.hashCode()) * 31;
        boolean z = this.isFavorite;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        int iHashCode2 = (((((iHashCode + r1) * 31) + this.url.hashCode()) * 31) + this.detailsButton.hashCode()) * 31;
        String str = this.discountText;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.deliveryDateText;
        int iHashCode4 = (iHashCode3 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.label;
        int iHashCode5 = (iHashCode4 + (str3 == null ? 0 : str3.hashCode())) * 31;
        BaseLinkButton baseLinkButton = this.actionButton;
        int iHashCode6 = (iHashCode5 + (baseLinkButton == null ? 0 : baseLinkButton.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        return iHashCode6 + (photosPhoto != null ? photosPhoto.hashCode() : 0);
    }

    public String toString() {
        return "AliexpressCarouselItem(id=" + this.id + ", title=" + this.title + ", price=" + this.price + ", isFavorite=" + this.isFavorite + ", url=" + this.url + ", detailsButton=" + this.detailsButton + ", discountText=" + this.discountText + ", deliveryDateText=" + this.deliveryDateText + ", label=" + this.label + ", actionButton=" + this.actionButton + ", photo=" + this.photo + ')';
    }

    public AliexpressCarouselItem(String id, String title, MarketPrice price, boolean z, String url, BaseLinkButton detailsButton, String str, String str2, String str3, BaseLinkButton baseLinkButton, PhotosPhoto photosPhoto) {
        Intrinsics.checkNotNullParameter(id, "id");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(detailsButton, "detailsButton");
        this.id = id;
        this.title = title;
        this.price = price;
        this.isFavorite = z;
        this.url = url;
        this.detailsButton = detailsButton;
        this.discountText = str;
        this.deliveryDateText = str2;
        this.label = str3;
        this.actionButton = baseLinkButton;
        this.photo = photosPhoto;
    }

    public /* synthetic */ AliexpressCarouselItem(String str, String str2, MarketPrice marketPrice, boolean z, String str3, BaseLinkButton baseLinkButton, String str4, String str5, String str6, BaseLinkButton baseLinkButton2, PhotosPhoto photosPhoto, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, str2, marketPrice, z, str3, baseLinkButton, (i & 64) != 0 ? null : str4, (i & 128) != 0 ? null : str5, (i & 256) != 0 ? null : str6, (i & 512) != 0 ? null : baseLinkButton2, (i & 1024) != 0 ? null : photosPhoto);
    }

    public final String getId() {
        return this.id;
    }

    public final String getTitle() {
        return this.title;
    }

    public final MarketPrice getPrice() {
        return this.price;
    }

    public final boolean isFavorite() {
        return this.isFavorite;
    }

    public final String getUrl() {
        return this.url;
    }

    public final BaseLinkButton getDetailsButton() {
        return this.detailsButton;
    }

    public final String getDiscountText() {
        return this.discountText;
    }

    public final String getDeliveryDateText() {
        return this.deliveryDateText;
    }

    public final String getLabel() {
        return this.label;
    }

    public final BaseLinkButton getActionButton() {
        return this.actionButton;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }
}
