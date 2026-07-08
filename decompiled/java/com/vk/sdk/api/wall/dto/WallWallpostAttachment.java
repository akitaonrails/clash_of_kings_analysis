package com.vk.sdk.api.wall.dto;

import com.google.android.gcm.GCMConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.audio.dto.AudioAudio;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.docs.dto.DocsDoc;
import com.vk.sdk.api.events.dto.EventsEventAttach;
import com.vk.sdk.api.groups.dto.GroupsGroupAttach;
import com.vk.sdk.api.market.dto.MarketMarketAlbum;
import com.vk.sdk.api.market.dto.MarketMarketItem;
import com.vk.sdk.api.pages.dto.PagesWikipageFull;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.photos.dto.PhotosPhotoAlbum;
import com.vk.sdk.api.polls.dto.PollsPoll;
import com.vk.sdk.api.video.dto.VideoVideo;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallWallpostAttachment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u008e\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b<\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001Bë\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u001b\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f\u0012\u0010\b\u0002\u0010 \u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'¢\u0006\u0002\u0010(J\t\u0010O\u001a\u00020\u0003HÆ\u0003J\u000b\u0010P\u001a\u0004\u0018\u00010\u0015HÆ\u0003J\u000b\u0010Q\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u000b\u0010R\u001a\u0004\u0018\u00010\u0019HÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\u001bHÆ\u0003J\u000b\u0010T\u001a\u0004\u0018\u00010\u001dHÆ\u0003J\u000b\u0010U\u001a\u0004\u0018\u00010\u001fHÆ\u0003J\u0011\u0010V\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010!HÆ\u0003J\u000b\u0010W\u001a\u0004\u0018\u00010#HÆ\u0003J\u000b\u0010X\u001a\u0004\u0018\u00010%HÆ\u0003J\u000b\u0010Y\u001a\u0004\u0018\u00010'HÆ\u0003J\u000b\u0010Z\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010[\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\\\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010]\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010^\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u0010_\u001a\u0004\u0018\u00010\u000fHÆ\u0003J\u000b\u0010`\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\u000b\u0010a\u001a\u0004\u0018\u00010\u0013HÆ\u0003Jñ\u0001\u0010b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00192\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f2\u0010\b\u0002\u0010 \u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#2\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'HÆ\u0001J\u0013\u0010c\u001a\u00020d2\b\u0010e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010f\u001a\u00020gHÖ\u0001J\t\u0010h\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010*R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010.R\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u00100R\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u00102R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u000f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u00106R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00108R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b9\u0010:R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u0010<R\u0018\u0010\u0018\u001a\u0004\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010>R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\u001b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010@R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u001d8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010BR\u0018\u0010\u001e\u001a\u0004\u0018\u00010\u001f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u001e\u0010 \u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010FR\u0018\u0010\"\u001a\u0004\u0018\u00010#8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bG\u0010HR\u0018\u0010$\u001a\u0004\u0018\u00010%8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bI\u0010JR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010LR\u0018\u0010&\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bM\u0010N¨\u0006i"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallWallpostAttachment;", "", "type", "Lcom/vk/sdk/api/wall/dto/WallWallpostAttachmentType;", "accessKey", "", "album", "Lcom/vk/sdk/api/photos/dto/PhotosPhotoAlbum;", GCMConstants.EXTRA_APPLICATION_PENDING_INTENT, "Lcom/vk/sdk/api/wall/dto/WallAppPost;", "audio", "Lcom/vk/sdk/api/audio/dto/AudioAudio;", "doc", "Lcom/vk/sdk/api/docs/dto/DocsDoc;", "event", "Lcom/vk/sdk/api/events/dto/EventsEventAttach;", "group", "Lcom/vk/sdk/api/groups/dto/GroupsGroupAttach;", "graffiti", "Lcom/vk/sdk/api/wall/dto/WallGraffiti;", "link", "Lcom/vk/sdk/api/base/dto/BaseLink;", "market", "Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "marketAlbum", "Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "note", "Lcom/vk/sdk/api/wall/dto/WallAttachedNote;", "page", "Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "photosList", "", "poll", "Lcom/vk/sdk/api/polls/dto/PollsPoll;", "postedPhoto", "Lcom/vk/sdk/api/wall/dto/WallPostedPhoto;", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "(Lcom/vk/sdk/api/wall/dto/WallWallpostAttachmentType;Ljava/lang/String;Lcom/vk/sdk/api/photos/dto/PhotosPhotoAlbum;Lcom/vk/sdk/api/wall/dto/WallAppPost;Lcom/vk/sdk/api/audio/dto/AudioAudio;Lcom/vk/sdk/api/docs/dto/DocsDoc;Lcom/vk/sdk/api/events/dto/EventsEventAttach;Lcom/vk/sdk/api/groups/dto/GroupsGroupAttach;Lcom/vk/sdk/api/wall/dto/WallGraffiti;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/market/dto/MarketMarketItem;Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;Lcom/vk/sdk/api/wall/dto/WallAttachedNote;Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Ljava/util/List;Lcom/vk/sdk/api/polls/dto/PollsPoll;Lcom/vk/sdk/api/wall/dto/WallPostedPhoto;Lcom/vk/sdk/api/video/dto/VideoVideo;)V", "getAccessKey", "()Ljava/lang/String;", "getAlbum", "()Lcom/vk/sdk/api/photos/dto/PhotosPhotoAlbum;", "getApp", "()Lcom/vk/sdk/api/wall/dto/WallAppPost;", "getAudio", "()Lcom/vk/sdk/api/audio/dto/AudioAudio;", "getDoc", "()Lcom/vk/sdk/api/docs/dto/DocsDoc;", "getEvent", "()Lcom/vk/sdk/api/events/dto/EventsEventAttach;", "getGraffiti", "()Lcom/vk/sdk/api/wall/dto/WallGraffiti;", "getGroup", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupAttach;", "getLink", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getMarket", "()Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "getMarketAlbum", "()Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "getNote", "()Lcom/vk/sdk/api/wall/dto/WallAttachedNote;", "getPage", "()Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPhotosList", "()Ljava/util/List;", "getPoll", "()Lcom/vk/sdk/api/polls/dto/PollsPoll;", "getPostedPhoto", "()Lcom/vk/sdk/api/wall/dto/WallPostedPhoto;", "getType", "()Lcom/vk/sdk/api/wall/dto/WallWallpostAttachmentType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallWallpostAttachment {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("album")
    private final PhotosPhotoAlbum album;

    @SerializedName(GCMConstants.EXTRA_APPLICATION_PENDING_INTENT)
    private final WallAppPost app;

    @SerializedName("audio")
    private final AudioAudio audio;

    @SerializedName("doc")
    private final DocsDoc doc;

    @SerializedName("event")
    private final EventsEventAttach event;

    @SerializedName("graffiti")
    private final WallGraffiti graffiti;

    @SerializedName("group")
    private final GroupsGroupAttach group;

    @SerializedName("link")
    private final BaseLink link;

    @SerializedName("market")
    private final MarketMarketItem market;

    @SerializedName("market_album")
    private final MarketMarketAlbum marketAlbum;

    @SerializedName("note")
    private final WallAttachedNote note;

    @SerializedName("page")
    private final PagesWikipageFull page;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("photos_list")
    private final List<String> photosList;

    @SerializedName("poll")
    private final PollsPoll poll;

    @SerializedName("posted_photo")
    private final WallPostedPhoto postedPhoto;

    @SerializedName("type")
    private final WallWallpostAttachmentType type;

    @SerializedName("video")
    private final VideoVideo video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final WallWallpostAttachmentType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final BaseLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final MarketMarketItem getMarket() {
        return this.market;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final MarketMarketAlbum getMarketAlbum() {
        return this.marketAlbum;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final WallAttachedNote getNote() {
        return this.note;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final PagesWikipageFull getPage() {
        return this.page;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final List<String> component16() {
        return this.photosList;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final PollsPoll getPoll() {
        return this.poll;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final WallPostedPhoto getPostedPhoto() {
        return this.postedPhoto;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final PhotosPhotoAlbum getAlbum() {
        return this.album;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final WallAppPost getApp() {
        return this.app;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final AudioAudio getAudio() {
        return this.audio;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final DocsDoc getDoc() {
        return this.doc;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final EventsEventAttach getEvent() {
        return this.event;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final GroupsGroupAttach getGroup() {
        return this.group;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final WallGraffiti getGraffiti() {
        return this.graffiti;
    }

    public final WallWallpostAttachment copy(WallWallpostAttachmentType type, String accessKey, PhotosPhotoAlbum album, WallAppPost app, AudioAudio audio, DocsDoc doc, EventsEventAttach event, GroupsGroupAttach group, WallGraffiti graffiti, BaseLink link, MarketMarketItem market, MarketMarketAlbum marketAlbum, WallAttachedNote note, PagesWikipageFull page, PhotosPhoto photo, List<String> photosList, PollsPoll poll, WallPostedPhoto postedPhoto, VideoVideo video) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new WallWallpostAttachment(type, accessKey, album, app, audio, doc, event, group, graffiti, link, market, marketAlbum, note, page, photo, photosList, poll, postedPhoto, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallWallpostAttachment)) {
            return false;
        }
        WallWallpostAttachment wallWallpostAttachment = (WallWallpostAttachment) other;
        return this.type == wallWallpostAttachment.type && Intrinsics.areEqual(this.accessKey, wallWallpostAttachment.accessKey) && Intrinsics.areEqual(this.album, wallWallpostAttachment.album) && Intrinsics.areEqual(this.app, wallWallpostAttachment.app) && Intrinsics.areEqual(this.audio, wallWallpostAttachment.audio) && Intrinsics.areEqual(this.doc, wallWallpostAttachment.doc) && Intrinsics.areEqual(this.event, wallWallpostAttachment.event) && Intrinsics.areEqual(this.group, wallWallpostAttachment.group) && Intrinsics.areEqual(this.graffiti, wallWallpostAttachment.graffiti) && Intrinsics.areEqual(this.link, wallWallpostAttachment.link) && Intrinsics.areEqual(this.market, wallWallpostAttachment.market) && Intrinsics.areEqual(this.marketAlbum, wallWallpostAttachment.marketAlbum) && Intrinsics.areEqual(this.note, wallWallpostAttachment.note) && Intrinsics.areEqual(this.page, wallWallpostAttachment.page) && Intrinsics.areEqual(this.photo, wallWallpostAttachment.photo) && Intrinsics.areEqual(this.photosList, wallWallpostAttachment.photosList) && Intrinsics.areEqual(this.poll, wallWallpostAttachment.poll) && Intrinsics.areEqual(this.postedPhoto, wallWallpostAttachment.postedPhoto) && Intrinsics.areEqual(this.video, wallWallpostAttachment.video);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        String str = this.accessKey;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        PhotosPhotoAlbum photosPhotoAlbum = this.album;
        int iHashCode3 = (iHashCode2 + (photosPhotoAlbum == null ? 0 : photosPhotoAlbum.hashCode())) * 31;
        WallAppPost wallAppPost = this.app;
        int iHashCode4 = (iHashCode3 + (wallAppPost == null ? 0 : wallAppPost.hashCode())) * 31;
        AudioAudio audioAudio = this.audio;
        int iHashCode5 = (iHashCode4 + (audioAudio == null ? 0 : audioAudio.hashCode())) * 31;
        DocsDoc docsDoc = this.doc;
        int iHashCode6 = (iHashCode5 + (docsDoc == null ? 0 : docsDoc.hashCode())) * 31;
        EventsEventAttach eventsEventAttach = this.event;
        int iHashCode7 = (iHashCode6 + (eventsEventAttach == null ? 0 : eventsEventAttach.hashCode())) * 31;
        GroupsGroupAttach groupsGroupAttach = this.group;
        int iHashCode8 = (iHashCode7 + (groupsGroupAttach == null ? 0 : groupsGroupAttach.hashCode())) * 31;
        WallGraffiti wallGraffiti = this.graffiti;
        int iHashCode9 = (iHashCode8 + (wallGraffiti == null ? 0 : wallGraffiti.hashCode())) * 31;
        BaseLink baseLink = this.link;
        int iHashCode10 = (iHashCode9 + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        MarketMarketItem marketMarketItem = this.market;
        int iHashCode11 = (iHashCode10 + (marketMarketItem == null ? 0 : marketMarketItem.hashCode())) * 31;
        MarketMarketAlbum marketMarketAlbum = this.marketAlbum;
        int iHashCode12 = (iHashCode11 + (marketMarketAlbum == null ? 0 : marketMarketAlbum.hashCode())) * 31;
        WallAttachedNote wallAttachedNote = this.note;
        int iHashCode13 = (iHashCode12 + (wallAttachedNote == null ? 0 : wallAttachedNote.hashCode())) * 31;
        PagesWikipageFull pagesWikipageFull = this.page;
        int iHashCode14 = (iHashCode13 + (pagesWikipageFull == null ? 0 : pagesWikipageFull.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode15 = (iHashCode14 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        List<String> list = this.photosList;
        int iHashCode16 = (iHashCode15 + (list == null ? 0 : list.hashCode())) * 31;
        PollsPoll pollsPoll = this.poll;
        int iHashCode17 = (iHashCode16 + (pollsPoll == null ? 0 : pollsPoll.hashCode())) * 31;
        WallPostedPhoto wallPostedPhoto = this.postedPhoto;
        int iHashCode18 = (iHashCode17 + (wallPostedPhoto == null ? 0 : wallPostedPhoto.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        return iHashCode18 + (videoVideo != null ? videoVideo.hashCode() : 0);
    }

    public String toString() {
        return "WallWallpostAttachment(type=" + this.type + ", accessKey=" + this.accessKey + ", album=" + this.album + ", app=" + this.app + ", audio=" + this.audio + ", doc=" + this.doc + ", event=" + this.event + ", group=" + this.group + ", graffiti=" + this.graffiti + ", link=" + this.link + ", market=" + this.market + ", marketAlbum=" + this.marketAlbum + ", note=" + this.note + ", page=" + this.page + ", photo=" + this.photo + ", photosList=" + this.photosList + ", poll=" + this.poll + ", postedPhoto=" + this.postedPhoto + ", video=" + this.video + ')';
    }

    public WallWallpostAttachment(WallWallpostAttachmentType type, String str, PhotosPhotoAlbum photosPhotoAlbum, WallAppPost wallAppPost, AudioAudio audioAudio, DocsDoc docsDoc, EventsEventAttach eventsEventAttach, GroupsGroupAttach groupsGroupAttach, WallGraffiti wallGraffiti, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, WallAttachedNote wallAttachedNote, PagesWikipageFull pagesWikipageFull, PhotosPhoto photosPhoto, List<String> list, PollsPoll pollsPoll, WallPostedPhoto wallPostedPhoto, VideoVideo videoVideo) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.accessKey = str;
        this.album = photosPhotoAlbum;
        this.app = wallAppPost;
        this.audio = audioAudio;
        this.doc = docsDoc;
        this.event = eventsEventAttach;
        this.group = groupsGroupAttach;
        this.graffiti = wallGraffiti;
        this.link = baseLink;
        this.market = marketMarketItem;
        this.marketAlbum = marketMarketAlbum;
        this.note = wallAttachedNote;
        this.page = pagesWikipageFull;
        this.photo = photosPhoto;
        this.photosList = list;
        this.poll = pollsPoll;
        this.postedPhoto = wallPostedPhoto;
        this.video = videoVideo;
    }

    public /* synthetic */ WallWallpostAttachment(WallWallpostAttachmentType wallWallpostAttachmentType, String str, PhotosPhotoAlbum photosPhotoAlbum, WallAppPost wallAppPost, AudioAudio audioAudio, DocsDoc docsDoc, EventsEventAttach eventsEventAttach, GroupsGroupAttach groupsGroupAttach, WallGraffiti wallGraffiti, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, WallAttachedNote wallAttachedNote, PagesWikipageFull pagesWikipageFull, PhotosPhoto photosPhoto, List list, PollsPoll pollsPoll, WallPostedPhoto wallPostedPhoto, VideoVideo videoVideo, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(wallWallpostAttachmentType, (i & 2) != 0 ? null : str, (i & 4) != 0 ? null : photosPhotoAlbum, (i & 8) != 0 ? null : wallAppPost, (i & 16) != 0 ? null : audioAudio, (i & 32) != 0 ? null : docsDoc, (i & 64) != 0 ? null : eventsEventAttach, (i & 128) != 0 ? null : groupsGroupAttach, (i & 256) != 0 ? null : wallGraffiti, (i & 512) != 0 ? null : baseLink, (i & 1024) != 0 ? null : marketMarketItem, (i & 2048) != 0 ? null : marketMarketAlbum, (i & 4096) != 0 ? null : wallAttachedNote, (i & 8192) != 0 ? null : pagesWikipageFull, (i & 16384) != 0 ? null : photosPhoto, (i & 32768) != 0 ? null : list, (i & 65536) != 0 ? null : pollsPoll, (i & 131072) != 0 ? null : wallPostedPhoto, (i & 262144) == 0 ? videoVideo : null);
    }

    public final WallWallpostAttachmentType getType() {
        return this.type;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final PhotosPhotoAlbum getAlbum() {
        return this.album;
    }

    public final WallAppPost getApp() {
        return this.app;
    }

    public final AudioAudio getAudio() {
        return this.audio;
    }

    public final DocsDoc getDoc() {
        return this.doc;
    }

    public final EventsEventAttach getEvent() {
        return this.event;
    }

    public final GroupsGroupAttach getGroup() {
        return this.group;
    }

    public final WallGraffiti getGraffiti() {
        return this.graffiti;
    }

    public final BaseLink getLink() {
        return this.link;
    }

    public final MarketMarketItem getMarket() {
        return this.market;
    }

    public final MarketMarketAlbum getMarketAlbum() {
        return this.marketAlbum;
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

    public final List<String> getPhotosList() {
        return this.photosList;
    }

    public final PollsPoll getPoll() {
        return this.poll;
    }

    public final WallPostedPhoto getPostedPhoto() {
        return this.postedPhoto;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }
}
