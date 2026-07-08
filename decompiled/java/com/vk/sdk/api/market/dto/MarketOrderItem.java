package com.vk.sdk.api.market.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketOrderItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000@\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\b\u001a\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BW\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0005\u0012\u0006\u0010\t\u001a\u00020\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e\u0012\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0010¢\u0006\u0002\u0010\u0011J\t\u0010!\u001a\u00020\u0003HÆ\u0003J\t\u0010\"\u001a\u00020\u0005HÆ\u0003J\t\u0010#\u001a\u00020\u0007HÆ\u0003J\t\u0010$\u001a\u00020\u0005HÆ\u0003J\t\u0010%\u001a\u00020\nHÆ\u0003J\u000b\u0010&\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u0010'\u001a\u0004\u0018\u00010\u000eHÆ\u0003J\u0011\u0010(\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0010HÆ\u0003Je\u0010)\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00052\b\b\u0002\u0010\t\u001a\u00020\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0010HÆ\u0001J\u0013\u0010*\u001a\u00020+2\b\u0010,\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010-\u001a\u00020\u0005HÖ\u0001J\t\u0010.\u001a\u00020\fHÖ\u0001R\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0018\u0010\r\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0016\u0010\b\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u0015R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u001e\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 ¨\u0006/"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketOrderItem;", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "itemId", "", FirebaseAnalytics.Param.PRICE, "Lcom/vk/sdk/api/market/dto/MarketPrice;", FirebaseAnalytics.Param.QUANTITY, "item", "Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "title", "", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "variants", "", "(Lcom/vk/dto/common/id/UserId;ILcom/vk/sdk/api/market/dto/MarketPrice;ILcom/vk/sdk/api/market/dto/MarketMarketItem;Ljava/lang/String;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Ljava/util/List;)V", "getItem", "()Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "getItemId", "()I", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getQuantity", "getTitle", "()Ljava/lang/String;", "getVariants", "()Ljava/util/List;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketOrderItem {

    @SerializedName("item")
    private final MarketMarketItem item;

    @SerializedName(FirebaseAnalytics.Param.ITEM_ID)
    private final int itemId;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName(FirebaseAnalytics.Param.PRICE)
    private final MarketPrice price;

    @SerializedName(FirebaseAnalytics.Param.QUANTITY)
    private final int quantity;

    @SerializedName("title")
    private final String title;

    @SerializedName("variants")
    private final List<String> variants;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getItemId() {
        return this.itemId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final MarketPrice getPrice() {
        return this.price;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getQuantity() {
        return this.quantity;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final MarketMarketItem getItem() {
        return this.item;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final List<String> component8() {
        return this.variants;
    }

    public final MarketOrderItem copy(UserId ownerId, int itemId, MarketPrice price, int quantity, MarketMarketItem item, String title, PhotosPhoto photo, List<String> variants) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(item, "item");
        return new MarketOrderItem(ownerId, itemId, price, quantity, item, title, photo, variants);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketOrderItem)) {
            return false;
        }
        MarketOrderItem marketOrderItem = (MarketOrderItem) other;
        return Intrinsics.areEqual(this.ownerId, marketOrderItem.ownerId) && this.itemId == marketOrderItem.itemId && Intrinsics.areEqual(this.price, marketOrderItem.price) && this.quantity == marketOrderItem.quantity && Intrinsics.areEqual(this.item, marketOrderItem.item) && Intrinsics.areEqual(this.title, marketOrderItem.title) && Intrinsics.areEqual(this.photo, marketOrderItem.photo) && Intrinsics.areEqual(this.variants, marketOrderItem.variants);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.ownerId.hashCode() * 31) + this.itemId) * 31) + this.price.hashCode()) * 31) + this.quantity) * 31) + this.item.hashCode()) * 31;
        String str = this.title;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode3 = (iHashCode2 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        List<String> list = this.variants;
        return iHashCode3 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "MarketOrderItem(ownerId=" + this.ownerId + ", itemId=" + this.itemId + ", price=" + this.price + ", quantity=" + this.quantity + ", item=" + this.item + ", title=" + this.title + ", photo=" + this.photo + ", variants=" + this.variants + ')';
    }

    public MarketOrderItem(UserId ownerId, int i, MarketPrice price, int i2, MarketMarketItem item, String str, PhotosPhoto photosPhoto, List<String> list) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(price, "price");
        Intrinsics.checkNotNullParameter(item, "item");
        this.ownerId = ownerId;
        this.itemId = i;
        this.price = price;
        this.quantity = i2;
        this.item = item;
        this.title = str;
        this.photo = photosPhoto;
        this.variants = list;
    }

    public /* synthetic */ MarketOrderItem(UserId userId, int i, MarketPrice marketPrice, int i2, MarketMarketItem marketMarketItem, String str, PhotosPhoto photosPhoto, List list, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(userId, i, marketPrice, i2, marketMarketItem, (i3 & 32) != 0 ? null : str, (i3 & 64) != 0 ? null : photosPhoto, (i3 & 128) != 0 ? null : list);
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final int getItemId() {
        return this.itemId;
    }

    public final MarketPrice getPrice() {
        return this.price;
    }

    public final int getQuantity() {
        return this.quantity;
    }

    public final MarketMarketItem getItem() {
        return this.item;
    }

    public final String getTitle() {
        return this.title;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final List<String> getVariants() {
        return this.variants;
    }
}
