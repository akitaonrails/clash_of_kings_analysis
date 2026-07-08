package com.vk.sdk.api.market.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MarketMarketAlbum.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u001c\b\u0086\b\u0018\u00002\u00020\u0001BQ\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e¢\u0006\u0002\u0010\u000fJ\t\u0010\u001c\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001d\u001a\u00020\u0005HÆ\u0003J\t\u0010\u001e\u001a\u00020\u0007HÆ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÆ\u0003J\t\u0010 \u001a\u00020\u0003HÆ\u0003J\u0010\u0010!\u001a\u0004\u0018\u00010\u000bHÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010\"\u001a\u0004\u0018\u00010\u000bHÆ\u0003¢\u0006\u0002\u0010\u0013J\u000b\u0010#\u001a\u0004\u0018\u00010\u000eHÆ\u0003Jd\u0010$\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000eHÆ\u0001¢\u0006\u0002\u0010%J\u0013\u0010&\u001a\u00020\u000b2\b\u0010'\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010(\u001a\u00020\u0003HÖ\u0001J\t\u0010)\u001a\u00020\u0007HÖ\u0001R\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0011R\u001a\u0010\f\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\f\u0010\u0013R\u001a\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\n\u0010\u0013R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0018\u0010\r\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0018R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u001aR\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u0011¨\u0006*"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "", "id", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "title", "", "count", "updatedTime", "isMain", "", "isHidden", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;IILjava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;)V", "getCount", "()I", "getId", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getTitle", "()Ljava/lang/String;", "getUpdatedTime", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;IILjava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;)Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketMarketAlbum {

    @SerializedName("count")
    private final int count;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_hidden")
    private final Boolean isHidden;

    @SerializedName("is_main")
    private final Boolean isMain;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("title")
    private final String title;

    @SerializedName("updated_time")
    private final int updatedTime;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getUpdatedTime() {
        return this.updatedTime;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Boolean getIsMain() {
        return this.isMain;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getIsHidden() {
        return this.isHidden;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final MarketMarketAlbum copy(int id, UserId ownerId, String title, int count, int updatedTime, Boolean isMain, Boolean isHidden, PhotosPhoto photo) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        return new MarketMarketAlbum(id, ownerId, title, count, updatedTime, isMain, isHidden, photo);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketMarketAlbum)) {
            return false;
        }
        MarketMarketAlbum marketMarketAlbum = (MarketMarketAlbum) other;
        return this.id == marketMarketAlbum.id && Intrinsics.areEqual(this.ownerId, marketMarketAlbum.ownerId) && Intrinsics.areEqual(this.title, marketMarketAlbum.title) && this.count == marketMarketAlbum.count && this.updatedTime == marketMarketAlbum.updatedTime && Intrinsics.areEqual(this.isMain, marketMarketAlbum.isMain) && Intrinsics.areEqual(this.isHidden, marketMarketAlbum.isHidden) && Intrinsics.areEqual(this.photo, marketMarketAlbum.photo);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.id * 31) + this.ownerId.hashCode()) * 31) + this.title.hashCode()) * 31) + this.count) * 31) + this.updatedTime) * 31;
        Boolean bool = this.isMain;
        int iHashCode2 = (iHashCode + (bool == null ? 0 : bool.hashCode())) * 31;
        Boolean bool2 = this.isHidden;
        int iHashCode3 = (iHashCode2 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        return iHashCode3 + (photosPhoto != null ? photosPhoto.hashCode() : 0);
    }

    public String toString() {
        return "MarketMarketAlbum(id=" + this.id + ", ownerId=" + this.ownerId + ", title=" + this.title + ", count=" + this.count + ", updatedTime=" + this.updatedTime + ", isMain=" + this.isMain + ", isHidden=" + this.isHidden + ", photo=" + this.photo + ')';
    }

    public MarketMarketAlbum(int i, UserId ownerId, String title, int i2, int i3, Boolean bool, Boolean bool2, PhotosPhoto photosPhoto) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        this.id = i;
        this.ownerId = ownerId;
        this.title = title;
        this.count = i2;
        this.updatedTime = i3;
        this.isMain = bool;
        this.isHidden = bool2;
        this.photo = photosPhoto;
    }

    public /* synthetic */ MarketMarketAlbum(int i, UserId userId, String str, int i2, int i3, Boolean bool, Boolean bool2, PhotosPhoto photosPhoto, int i4, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, userId, str, i2, i3, (i4 & 32) != 0 ? null : bool, (i4 & 64) != 0 ? null : bool2, (i4 & 128) != 0 ? null : photosPhoto);
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getTitle() {
        return this.title;
    }

    public final int getCount() {
        return this.count;
    }

    public final int getUpdatedTime() {
        return this.updatedTime;
    }

    public final Boolean isMain() {
        return this.isMain;
    }

    public final Boolean isHidden() {
        return this.isHidden;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }
}
