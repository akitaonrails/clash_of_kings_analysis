package com.vk.sdk.api.fave.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.market.dto.MarketMarketItem;
import com.vk.sdk.api.video.dto.VideoVideo;
import com.vk.sdk.api.wall.dto.WallWallpostFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: FaveBookmark.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000F\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u001e\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B[\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u0007\u0012\u0006\u0010\t\u001a\u00020\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010\u0013J\t\u0010$\u001a\u00020\u0003HÆ\u0003J\t\u0010%\u001a\u00020\u0005HÆ\u0003J\u000f\u0010&\u001a\b\u0012\u0004\u0012\u00020\b0\u0007HÆ\u0003J\t\u0010'\u001a\u00020\nHÆ\u0003J\u000b\u0010(\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u0010)\u001a\u0004\u0018\u00010\u000eHÆ\u0003J\u000b\u0010*\u001a\u0004\u0018\u00010\u0010HÆ\u0003J\u000b\u0010+\u001a\u0004\u0018\u00010\u0012HÆ\u0003Jg\u0010,\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\u000e\b\u0002\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u00072\b\b\u0002\u0010\t\u001a\u00020\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012HÆ\u0001J\u0013\u0010-\u001a\u00020\u00052\b\u0010.\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010/\u001a\u00020\u0003HÖ\u0001J\t\u00100\u001a\u000201HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0018\u0010\r\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u001c\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010!R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#¨\u00062"}, d2 = {"Lcom/vk/sdk/api/fave/dto/FaveBookmark;", "", "addedDate", "", "seen", "", "tags", "", "Lcom/vk/sdk/api/fave/dto/FaveTag;", "type", "Lcom/vk/sdk/api/fave/dto/FaveBookmarkType;", "link", "Lcom/vk/sdk/api/base/dto/BaseLink;", "post", "Lcom/vk/sdk/api/wall/dto/WallWallpostFull;", "product", "Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "(IZLjava/util/List;Lcom/vk/sdk/api/fave/dto/FaveBookmarkType;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/wall/dto/WallWallpostFull;Lcom/vk/sdk/api/market/dto/MarketMarketItem;Lcom/vk/sdk/api/video/dto/VideoVideo;)V", "getAddedDate", "()I", "getLink", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getPost", "()Lcom/vk/sdk/api/wall/dto/WallWallpostFull;", "getProduct", "()Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "getSeen", "()Z", "getTags", "()Ljava/util/List;", "getType", "()Lcom/vk/sdk/api/fave/dto/FaveBookmarkType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class FaveBookmark {

    @SerializedName("added_date")
    private final int addedDate;

    @SerializedName("link")
    private final BaseLink link;

    @SerializedName("post")
    private final WallWallpostFull post;

    @SerializedName("product")
    private final MarketMarketItem product;

    @SerializedName("seen")
    private final boolean seen;

    @SerializedName("tags")
    private final List<FaveTag> tags;

    @SerializedName("type")
    private final FaveBookmarkType type;

    @SerializedName("video")
    private final VideoVideo video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAddedDate() {
        return this.addedDate;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final boolean getSeen() {
        return this.seen;
    }

    public final List<FaveTag> component3() {
        return this.tags;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final FaveBookmarkType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final WallWallpostFull getPost() {
        return this.post;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final MarketMarketItem getProduct() {
        return this.product;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    public final FaveBookmark copy(int addedDate, boolean seen, List<FaveTag> tags, FaveBookmarkType type, BaseLink link, WallWallpostFull post, MarketMarketItem product, VideoVideo video) {
        Intrinsics.checkNotNullParameter(tags, "tags");
        Intrinsics.checkNotNullParameter(type, "type");
        return new FaveBookmark(addedDate, seen, tags, type, link, post, product, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof FaveBookmark)) {
            return false;
        }
        FaveBookmark faveBookmark = (FaveBookmark) other;
        return this.addedDate == faveBookmark.addedDate && this.seen == faveBookmark.seen && Intrinsics.areEqual(this.tags, faveBookmark.tags) && this.type == faveBookmark.type && Intrinsics.areEqual(this.link, faveBookmark.link) && Intrinsics.areEqual(this.post, faveBookmark.post) && Intrinsics.areEqual(this.product, faveBookmark.product) && Intrinsics.areEqual(this.video, faveBookmark.video);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v1, types: [int] */
    /* JADX WARN: Type inference failed for: r1v19 */
    /* JADX WARN: Type inference failed for: r1v20 */
    public int hashCode() {
        int i = this.addedDate * 31;
        boolean z = this.seen;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        int iHashCode = (((((i + r1) * 31) + this.tags.hashCode()) * 31) + this.type.hashCode()) * 31;
        BaseLink baseLink = this.link;
        int iHashCode2 = (iHashCode + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        WallWallpostFull wallWallpostFull = this.post;
        int iHashCode3 = (iHashCode2 + (wallWallpostFull == null ? 0 : wallWallpostFull.hashCode())) * 31;
        MarketMarketItem marketMarketItem = this.product;
        int iHashCode4 = (iHashCode3 + (marketMarketItem == null ? 0 : marketMarketItem.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        return iHashCode4 + (videoVideo != null ? videoVideo.hashCode() : 0);
    }

    public String toString() {
        return "FaveBookmark(addedDate=" + this.addedDate + ", seen=" + this.seen + ", tags=" + this.tags + ", type=" + this.type + ", link=" + this.link + ", post=" + this.post + ", product=" + this.product + ", video=" + this.video + ')';
    }

    public FaveBookmark(int i, boolean z, List<FaveTag> tags, FaveBookmarkType type, BaseLink baseLink, WallWallpostFull wallWallpostFull, MarketMarketItem marketMarketItem, VideoVideo videoVideo) {
        Intrinsics.checkNotNullParameter(tags, "tags");
        Intrinsics.checkNotNullParameter(type, "type");
        this.addedDate = i;
        this.seen = z;
        this.tags = tags;
        this.type = type;
        this.link = baseLink;
        this.post = wallWallpostFull;
        this.product = marketMarketItem;
        this.video = videoVideo;
    }

    public /* synthetic */ FaveBookmark(int i, boolean z, List list, FaveBookmarkType faveBookmarkType, BaseLink baseLink, WallWallpostFull wallWallpostFull, MarketMarketItem marketMarketItem, VideoVideo videoVideo, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, z, list, faveBookmarkType, (i2 & 16) != 0 ? null : baseLink, (i2 & 32) != 0 ? null : wallWallpostFull, (i2 & 64) != 0 ? null : marketMarketItem, (i2 & 128) != 0 ? null : videoVideo);
    }

    public final int getAddedDate() {
        return this.addedDate;
    }

    public final boolean getSeen() {
        return this.seen;
    }

    public final List<FaveTag> getTags() {
        return this.tags;
    }

    public final FaveBookmarkType getType() {
        return this.type;
    }

    public final BaseLink getLink() {
        return this.link;
    }

    public final WallWallpostFull getPost() {
        return this.post;
    }

    public final MarketMarketItem getProduct() {
        return this.product;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }
}
