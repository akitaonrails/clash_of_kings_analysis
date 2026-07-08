package com.vk.sdk.api.wall.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.audio.dto.AudioAudio;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.base.dto.BaseSticker;
import com.vk.sdk.api.docs.dto.DocsDoc;
import com.vk.sdk.api.market.dto.MarketMarketAlbum;
import com.vk.sdk.api.market.dto.MarketMarketItem;
import com.vk.sdk.api.pages.dto.PagesWikipageFull;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.video.dto.VideoVideo;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallCommentAttachment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000b\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b$\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0085\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017¢\u0006\u0002\u0010\u0018J\t\u0010/\u001a\u00020\u0003HÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\u0015HÆ\u0003J\u000b\u00101\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u00103\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u00104\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u00105\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u00106\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00107\u001a\u0004\u0018\u00010\u000fHÆ\u0003J\u000b\u00108\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\u000b\u00109\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u008b\u0001\u0010:\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017HÆ\u0001J\u0013\u0010;\u001a\u00020<2\b\u0010=\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010>\u001a\u00020?HÖ\u0001J\t\u0010@\u001a\u00020AHÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u001aR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u001cR\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\"R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u000f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010$R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010&R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010*R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010.¨\u0006B"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallCommentAttachment;", "", "type", "Lcom/vk/sdk/api/wall/dto/WallCommentAttachmentType;", "audio", "Lcom/vk/sdk/api/audio/dto/AudioAudio;", "doc", "Lcom/vk/sdk/api/docs/dto/DocsDoc;", "link", "Lcom/vk/sdk/api/base/dto/BaseLink;", "market", "Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "marketMarketAlbum", "Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "note", "Lcom/vk/sdk/api/wall/dto/WallAttachedNote;", "page", "Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "sticker", "Lcom/vk/sdk/api/base/dto/BaseSticker;", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "(Lcom/vk/sdk/api/wall/dto/WallCommentAttachmentType;Lcom/vk/sdk/api/audio/dto/AudioAudio;Lcom/vk/sdk/api/docs/dto/DocsDoc;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/market/dto/MarketMarketItem;Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;Lcom/vk/sdk/api/wall/dto/WallAttachedNote;Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Lcom/vk/sdk/api/base/dto/BaseSticker;Lcom/vk/sdk/api/video/dto/VideoVideo;)V", "getAudio", "()Lcom/vk/sdk/api/audio/dto/AudioAudio;", "getDoc", "()Lcom/vk/sdk/api/docs/dto/DocsDoc;", "getLink", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getMarket", "()Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "getMarketMarketAlbum", "()Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "getNote", "()Lcom/vk/sdk/api/wall/dto/WallAttachedNote;", "getPage", "()Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getSticker", "()Lcom/vk/sdk/api/base/dto/BaseSticker;", "getType", "()Lcom/vk/sdk/api/wall/dto/WallCommentAttachmentType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallCommentAttachment {

    @SerializedName("audio")
    private final AudioAudio audio;

    @SerializedName("doc")
    private final DocsDoc doc;

    @SerializedName("link")
    private final BaseLink link;

    @SerializedName("market")
    private final MarketMarketItem market;

    @SerializedName("market_market_album")
    private final MarketMarketAlbum marketMarketAlbum;

    @SerializedName("note")
    private final WallAttachedNote note;

    @SerializedName("page")
    private final PagesWikipageFull page;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("sticker")
    private final BaseSticker sticker;

    @SerializedName("type")
    private final WallCommentAttachmentType type;

    @SerializedName("video")
    private final VideoVideo video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final WallCommentAttachmentType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final BaseSticker getSticker() {
        return this.sticker;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final AudioAudio getAudio() {
        return this.audio;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final DocsDoc getDoc() {
        return this.doc;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final MarketMarketItem getMarket() {
        return this.market;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final MarketMarketAlbum getMarketMarketAlbum() {
        return this.marketMarketAlbum;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final WallAttachedNote getNote() {
        return this.note;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final PagesWikipageFull getPage() {
        return this.page;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final WallCommentAttachment copy(WallCommentAttachmentType type, AudioAudio audio, DocsDoc doc, BaseLink link, MarketMarketItem market, MarketMarketAlbum marketMarketAlbum, WallAttachedNote note, PagesWikipageFull page, PhotosPhoto photo, BaseSticker sticker, VideoVideo video) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new WallCommentAttachment(type, audio, doc, link, market, marketMarketAlbum, note, page, photo, sticker, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallCommentAttachment)) {
            return false;
        }
        WallCommentAttachment wallCommentAttachment = (WallCommentAttachment) other;
        return this.type == wallCommentAttachment.type && Intrinsics.areEqual(this.audio, wallCommentAttachment.audio) && Intrinsics.areEqual(this.doc, wallCommentAttachment.doc) && Intrinsics.areEqual(this.link, wallCommentAttachment.link) && Intrinsics.areEqual(this.market, wallCommentAttachment.market) && Intrinsics.areEqual(this.marketMarketAlbum, wallCommentAttachment.marketMarketAlbum) && Intrinsics.areEqual(this.note, wallCommentAttachment.note) && Intrinsics.areEqual(this.page, wallCommentAttachment.page) && Intrinsics.areEqual(this.photo, wallCommentAttachment.photo) && Intrinsics.areEqual(this.sticker, wallCommentAttachment.sticker) && Intrinsics.areEqual(this.video, wallCommentAttachment.video);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        AudioAudio audioAudio = this.audio;
        int iHashCode2 = (iHashCode + (audioAudio == null ? 0 : audioAudio.hashCode())) * 31;
        DocsDoc docsDoc = this.doc;
        int iHashCode3 = (iHashCode2 + (docsDoc == null ? 0 : docsDoc.hashCode())) * 31;
        BaseLink baseLink = this.link;
        int iHashCode4 = (iHashCode3 + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        MarketMarketItem marketMarketItem = this.market;
        int iHashCode5 = (iHashCode4 + (marketMarketItem == null ? 0 : marketMarketItem.hashCode())) * 31;
        MarketMarketAlbum marketMarketAlbum = this.marketMarketAlbum;
        int iHashCode6 = (iHashCode5 + (marketMarketAlbum == null ? 0 : marketMarketAlbum.hashCode())) * 31;
        WallAttachedNote wallAttachedNote = this.note;
        int iHashCode7 = (iHashCode6 + (wallAttachedNote == null ? 0 : wallAttachedNote.hashCode())) * 31;
        PagesWikipageFull pagesWikipageFull = this.page;
        int iHashCode8 = (iHashCode7 + (pagesWikipageFull == null ? 0 : pagesWikipageFull.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode9 = (iHashCode8 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        BaseSticker baseSticker = this.sticker;
        int iHashCode10 = (iHashCode9 + (baseSticker == null ? 0 : baseSticker.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        return iHashCode10 + (videoVideo != null ? videoVideo.hashCode() : 0);
    }

    public String toString() {
        return "WallCommentAttachment(type=" + this.type + ", audio=" + this.audio + ", doc=" + this.doc + ", link=" + this.link + ", market=" + this.market + ", marketMarketAlbum=" + this.marketMarketAlbum + ", note=" + this.note + ", page=" + this.page + ", photo=" + this.photo + ", sticker=" + this.sticker + ", video=" + this.video + ')';
    }

    public WallCommentAttachment(WallCommentAttachmentType type, AudioAudio audioAudio, DocsDoc docsDoc, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, WallAttachedNote wallAttachedNote, PagesWikipageFull pagesWikipageFull, PhotosPhoto photosPhoto, BaseSticker baseSticker, VideoVideo videoVideo) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.audio = audioAudio;
        this.doc = docsDoc;
        this.link = baseLink;
        this.market = marketMarketItem;
        this.marketMarketAlbum = marketMarketAlbum;
        this.note = wallAttachedNote;
        this.page = pagesWikipageFull;
        this.photo = photosPhoto;
        this.sticker = baseSticker;
        this.video = videoVideo;
    }

    public /* synthetic */ WallCommentAttachment(WallCommentAttachmentType wallCommentAttachmentType, AudioAudio audioAudio, DocsDoc docsDoc, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, WallAttachedNote wallAttachedNote, PagesWikipageFull pagesWikipageFull, PhotosPhoto photosPhoto, BaseSticker baseSticker, VideoVideo videoVideo, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(wallCommentAttachmentType, (i & 2) != 0 ? null : audioAudio, (i & 4) != 0 ? null : docsDoc, (i & 8) != 0 ? null : baseLink, (i & 16) != 0 ? null : marketMarketItem, (i & 32) != 0 ? null : marketMarketAlbum, (i & 64) != 0 ? null : wallAttachedNote, (i & 128) != 0 ? null : pagesWikipageFull, (i & 256) != 0 ? null : photosPhoto, (i & 512) != 0 ? null : baseSticker, (i & 1024) == 0 ? videoVideo : null);
    }

    public final WallCommentAttachmentType getType() {
        return this.type;
    }

    public final AudioAudio getAudio() {
        return this.audio;
    }

    public final DocsDoc getDoc() {
        return this.doc;
    }

    public final BaseLink getLink() {
        return this.link;
    }

    public final MarketMarketItem getMarket() {
        return this.market;
    }

    public final MarketMarketAlbum getMarketMarketAlbum() {
        return this.marketMarketAlbum;
    }

    public final WallAttachedNote getNote() {
        return this.note;
    }

    public final PagesWikipageFull getPage() {
        return this.page;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final BaseSticker getSticker() {
        return this.sticker;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }
}
