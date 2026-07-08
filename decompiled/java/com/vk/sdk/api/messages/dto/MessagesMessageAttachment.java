package com.vk.sdk.api.messages.dto;

import androidx.core.app.NotificationCompat;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.audio.dto.AudioAudio;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.base.dto.BaseSticker;
import com.vk.sdk.api.calls.dto.CallsCall;
import com.vk.sdk.api.docs.dto.DocsDoc;
import com.vk.sdk.api.gifts.dto.GiftsLayout;
import com.vk.sdk.api.market.dto.MarketMarketAlbum;
import com.vk.sdk.api.market.dto.MarketMarketItem;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.polls.dto.PollsPoll;
import com.vk.sdk.api.stories.dto.StoriesStory;
import com.vk.sdk.api.video.dto.VideoVideo;
import com.vk.sdk.api.wall.dto.WallWallComment;
import com.vk.sdk.api.wall.dto.WallWallpostFull;
import io.branch.referral.Branch;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesMessageAttachment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0086\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b6\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BÍ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u001b\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#¢\u0006\u0002\u0010$J\t\u0010G\u001a\u00020\u0003HÆ\u0003J\u000b\u0010H\u001a\u0004\u0018\u00010\u0015HÆ\u0003J\u000b\u0010I\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u000b\u0010J\u001a\u0004\u0018\u00010\u0019HÆ\u0003J\u000b\u0010K\u001a\u0004\u0018\u00010\u001bHÆ\u0003J\u000b\u0010L\u001a\u0004\u0018\u00010\u001dHÆ\u0003J\u000b\u0010M\u001a\u0004\u0018\u00010\u001fHÆ\u0003J\u000b\u0010N\u001a\u0004\u0018\u00010!HÆ\u0003J\u000b\u0010O\u001a\u0004\u0018\u00010#HÆ\u0003J\u000b\u0010P\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010Q\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010R\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010T\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u0010U\u001a\u0004\u0018\u00010\u000fHÆ\u0003J\u000b\u0010V\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\u000b\u0010W\u001a\u0004\u0018\u00010\u0013HÆ\u0003JÓ\u0001\u0010X\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00192\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#HÆ\u0001J\u0013\u0010Y\u001a\u00020Z2\b\u0010[\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\\\u001a\u00020]HÖ\u0001J\t\u0010^\u001a\u00020_HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010&R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010*R\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010,R\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010.R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u000f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b/\u00100R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u00102R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u00106R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00108R\u0018\u0010\"\u001a\u0004\u0018\u00010#8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b9\u0010:R\u0018\u0010\u0018\u001a\u0004\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u0010<R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\u001b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010>R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010@R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u001d8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010BR\u0018\u0010\u001e\u001a\u0004\u0018\u00010\u001f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u0018\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010F¨\u0006`"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachment;", "", "type", "Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachmentType;", "audio", "Lcom/vk/sdk/api/audio/dto/AudioAudio;", "audioMessage", "Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", NotificationCompat.CATEGORY_CALL, "Lcom/vk/sdk/api/calls/dto/CallsCall;", "doc", "Lcom/vk/sdk/api/docs/dto/DocsDoc;", Branch.FEATURE_TAG_GIFT, "Lcom/vk/sdk/api/gifts/dto/GiftsLayout;", "graffiti", "Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;", "link", "Lcom/vk/sdk/api/base/dto/BaseLink;", "market", "Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "marketMarketAlbum", "Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "sticker", "Lcom/vk/sdk/api/base/dto/BaseSticker;", "story", "Lcom/vk/sdk/api/stories/dto/StoriesStory;", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "wall", "Lcom/vk/sdk/api/wall/dto/WallWallpostFull;", "wallReply", "Lcom/vk/sdk/api/wall/dto/WallWallComment;", "poll", "Lcom/vk/sdk/api/polls/dto/PollsPoll;", "(Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachmentType;Lcom/vk/sdk/api/audio/dto/AudioAudio;Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;Lcom/vk/sdk/api/calls/dto/CallsCall;Lcom/vk/sdk/api/docs/dto/DocsDoc;Lcom/vk/sdk/api/gifts/dto/GiftsLayout;Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/market/dto/MarketMarketItem;Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Lcom/vk/sdk/api/base/dto/BaseSticker;Lcom/vk/sdk/api/stories/dto/StoriesStory;Lcom/vk/sdk/api/video/dto/VideoVideo;Lcom/vk/sdk/api/wall/dto/WallWallpostFull;Lcom/vk/sdk/api/wall/dto/WallWallComment;Lcom/vk/sdk/api/polls/dto/PollsPoll;)V", "getAudio", "()Lcom/vk/sdk/api/audio/dto/AudioAudio;", "getAudioMessage", "()Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", "getCall", "()Lcom/vk/sdk/api/calls/dto/CallsCall;", "getDoc", "()Lcom/vk/sdk/api/docs/dto/DocsDoc;", "getGift", "()Lcom/vk/sdk/api/gifts/dto/GiftsLayout;", "getGraffiti", "()Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;", "getLink", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getMarket", "()Lcom/vk/sdk/api/market/dto/MarketMarketItem;", "getMarketMarketAlbum", "()Lcom/vk/sdk/api/market/dto/MarketMarketAlbum;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPoll", "()Lcom/vk/sdk/api/polls/dto/PollsPoll;", "getSticker", "()Lcom/vk/sdk/api/base/dto/BaseSticker;", "getStory", "()Lcom/vk/sdk/api/stories/dto/StoriesStory;", "getType", "()Lcom/vk/sdk/api/messages/dto/MessagesMessageAttachmentType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "getWall", "()Lcom/vk/sdk/api/wall/dto/WallWallpostFull;", "getWallReply", "()Lcom/vk/sdk/api/wall/dto/WallWallComment;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesMessageAttachment {

    @SerializedName("audio")
    private final AudioAudio audio;

    @SerializedName("audio_message")
    private final MessagesAudioMessage audioMessage;

    @SerializedName(NotificationCompat.CATEGORY_CALL)
    private final CallsCall call;

    @SerializedName("doc")
    private final DocsDoc doc;

    @SerializedName(Branch.FEATURE_TAG_GIFT)
    private final GiftsLayout gift;

    @SerializedName("graffiti")
    private final MessagesGraffiti graffiti;

    @SerializedName("link")
    private final BaseLink link;

    @SerializedName("market")
    private final MarketMarketItem market;

    @SerializedName("market_market_album")
    private final MarketMarketAlbum marketMarketAlbum;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("poll")
    private final PollsPoll poll;

    @SerializedName("sticker")
    private final BaseSticker sticker;

    @SerializedName("story")
    private final StoriesStory story;

    @SerializedName("type")
    private final MessagesMessageAttachmentType type;

    @SerializedName("video")
    private final VideoVideo video;

    @SerializedName("wall")
    private final WallWallpostFull wall;

    @SerializedName("wall_reply")
    private final WallWallComment wallReply;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesMessageAttachmentType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final MarketMarketAlbum getMarketMarketAlbum() {
        return this.marketMarketAlbum;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseSticker getSticker() {
        return this.sticker;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final StoriesStory getStory() {
        return this.story;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final WallWallpostFull getWall() {
        return this.wall;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final WallWallComment getWallReply() {
        return this.wallReply;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final PollsPoll getPoll() {
        return this.poll;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final AudioAudio getAudio() {
        return this.audio;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final MessagesAudioMessage getAudioMessage() {
        return this.audioMessage;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final CallsCall getCall() {
        return this.call;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final DocsDoc getDoc() {
        return this.doc;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final GiftsLayout getGift() {
        return this.gift;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final MessagesGraffiti getGraffiti() {
        return this.graffiti;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final BaseLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final MarketMarketItem getMarket() {
        return this.market;
    }

    public final MessagesMessageAttachment copy(MessagesMessageAttachmentType type, AudioAudio audio, MessagesAudioMessage audioMessage, CallsCall call, DocsDoc doc, GiftsLayout gift, MessagesGraffiti graffiti, BaseLink link, MarketMarketItem market, MarketMarketAlbum marketMarketAlbum, PhotosPhoto photo, BaseSticker sticker, StoriesStory story, VideoVideo video, WallWallpostFull wall, WallWallComment wallReply, PollsPoll poll) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new MessagesMessageAttachment(type, audio, audioMessage, call, doc, gift, graffiti, link, market, marketMarketAlbum, photo, sticker, story, video, wall, wallReply, poll);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesMessageAttachment)) {
            return false;
        }
        MessagesMessageAttachment messagesMessageAttachment = (MessagesMessageAttachment) other;
        return this.type == messagesMessageAttachment.type && Intrinsics.areEqual(this.audio, messagesMessageAttachment.audio) && Intrinsics.areEqual(this.audioMessage, messagesMessageAttachment.audioMessage) && Intrinsics.areEqual(this.call, messagesMessageAttachment.call) && Intrinsics.areEqual(this.doc, messagesMessageAttachment.doc) && Intrinsics.areEqual(this.gift, messagesMessageAttachment.gift) && Intrinsics.areEqual(this.graffiti, messagesMessageAttachment.graffiti) && Intrinsics.areEqual(this.link, messagesMessageAttachment.link) && Intrinsics.areEqual(this.market, messagesMessageAttachment.market) && Intrinsics.areEqual(this.marketMarketAlbum, messagesMessageAttachment.marketMarketAlbum) && Intrinsics.areEqual(this.photo, messagesMessageAttachment.photo) && Intrinsics.areEqual(this.sticker, messagesMessageAttachment.sticker) && Intrinsics.areEqual(this.story, messagesMessageAttachment.story) && Intrinsics.areEqual(this.video, messagesMessageAttachment.video) && Intrinsics.areEqual(this.wall, messagesMessageAttachment.wall) && Intrinsics.areEqual(this.wallReply, messagesMessageAttachment.wallReply) && Intrinsics.areEqual(this.poll, messagesMessageAttachment.poll);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        AudioAudio audioAudio = this.audio;
        int iHashCode2 = (iHashCode + (audioAudio == null ? 0 : audioAudio.hashCode())) * 31;
        MessagesAudioMessage messagesAudioMessage = this.audioMessage;
        int iHashCode3 = (iHashCode2 + (messagesAudioMessage == null ? 0 : messagesAudioMessage.hashCode())) * 31;
        CallsCall callsCall = this.call;
        int iHashCode4 = (iHashCode3 + (callsCall == null ? 0 : callsCall.hashCode())) * 31;
        DocsDoc docsDoc = this.doc;
        int iHashCode5 = (iHashCode4 + (docsDoc == null ? 0 : docsDoc.hashCode())) * 31;
        GiftsLayout giftsLayout = this.gift;
        int iHashCode6 = (iHashCode5 + (giftsLayout == null ? 0 : giftsLayout.hashCode())) * 31;
        MessagesGraffiti messagesGraffiti = this.graffiti;
        int iHashCode7 = (iHashCode6 + (messagesGraffiti == null ? 0 : messagesGraffiti.hashCode())) * 31;
        BaseLink baseLink = this.link;
        int iHashCode8 = (iHashCode7 + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        MarketMarketItem marketMarketItem = this.market;
        int iHashCode9 = (iHashCode8 + (marketMarketItem == null ? 0 : marketMarketItem.hashCode())) * 31;
        MarketMarketAlbum marketMarketAlbum = this.marketMarketAlbum;
        int iHashCode10 = (iHashCode9 + (marketMarketAlbum == null ? 0 : marketMarketAlbum.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode11 = (iHashCode10 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        BaseSticker baseSticker = this.sticker;
        int iHashCode12 = (iHashCode11 + (baseSticker == null ? 0 : baseSticker.hashCode())) * 31;
        StoriesStory storiesStory = this.story;
        int iHashCode13 = (iHashCode12 + (storiesStory == null ? 0 : storiesStory.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        int iHashCode14 = (iHashCode13 + (videoVideo == null ? 0 : videoVideo.hashCode())) * 31;
        WallWallpostFull wallWallpostFull = this.wall;
        int iHashCode15 = (iHashCode14 + (wallWallpostFull == null ? 0 : wallWallpostFull.hashCode())) * 31;
        WallWallComment wallWallComment = this.wallReply;
        int iHashCode16 = (iHashCode15 + (wallWallComment == null ? 0 : wallWallComment.hashCode())) * 31;
        PollsPoll pollsPoll = this.poll;
        return iHashCode16 + (pollsPoll != null ? pollsPoll.hashCode() : 0);
    }

    public String toString() {
        return "MessagesMessageAttachment(type=" + this.type + ", audio=" + this.audio + ", audioMessage=" + this.audioMessage + ", call=" + this.call + ", doc=" + this.doc + ", gift=" + this.gift + ", graffiti=" + this.graffiti + ", link=" + this.link + ", market=" + this.market + ", marketMarketAlbum=" + this.marketMarketAlbum + ", photo=" + this.photo + ", sticker=" + this.sticker + ", story=" + this.story + ", video=" + this.video + ", wall=" + this.wall + ", wallReply=" + this.wallReply + ", poll=" + this.poll + ')';
    }

    public MessagesMessageAttachment(MessagesMessageAttachmentType type, AudioAudio audioAudio, MessagesAudioMessage messagesAudioMessage, CallsCall callsCall, DocsDoc docsDoc, GiftsLayout giftsLayout, MessagesGraffiti messagesGraffiti, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, PhotosPhoto photosPhoto, BaseSticker baseSticker, StoriesStory storiesStory, VideoVideo videoVideo, WallWallpostFull wallWallpostFull, WallWallComment wallWallComment, PollsPoll pollsPoll) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.audio = audioAudio;
        this.audioMessage = messagesAudioMessage;
        this.call = callsCall;
        this.doc = docsDoc;
        this.gift = giftsLayout;
        this.graffiti = messagesGraffiti;
        this.link = baseLink;
        this.market = marketMarketItem;
        this.marketMarketAlbum = marketMarketAlbum;
        this.photo = photosPhoto;
        this.sticker = baseSticker;
        this.story = storiesStory;
        this.video = videoVideo;
        this.wall = wallWallpostFull;
        this.wallReply = wallWallComment;
        this.poll = pollsPoll;
    }

    public /* synthetic */ MessagesMessageAttachment(MessagesMessageAttachmentType messagesMessageAttachmentType, AudioAudio audioAudio, MessagesAudioMessage messagesAudioMessage, CallsCall callsCall, DocsDoc docsDoc, GiftsLayout giftsLayout, MessagesGraffiti messagesGraffiti, BaseLink baseLink, MarketMarketItem marketMarketItem, MarketMarketAlbum marketMarketAlbum, PhotosPhoto photosPhoto, BaseSticker baseSticker, StoriesStory storiesStory, VideoVideo videoVideo, WallWallpostFull wallWallpostFull, WallWallComment wallWallComment, PollsPoll pollsPoll, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesMessageAttachmentType, (i & 2) != 0 ? null : audioAudio, (i & 4) != 0 ? null : messagesAudioMessage, (i & 8) != 0 ? null : callsCall, (i & 16) != 0 ? null : docsDoc, (i & 32) != 0 ? null : giftsLayout, (i & 64) != 0 ? null : messagesGraffiti, (i & 128) != 0 ? null : baseLink, (i & 256) != 0 ? null : marketMarketItem, (i & 512) != 0 ? null : marketMarketAlbum, (i & 1024) != 0 ? null : photosPhoto, (i & 2048) != 0 ? null : baseSticker, (i & 4096) != 0 ? null : storiesStory, (i & 8192) != 0 ? null : videoVideo, (i & 16384) != 0 ? null : wallWallpostFull, (i & 32768) != 0 ? null : wallWallComment, (i & 65536) == 0 ? pollsPoll : null);
    }

    public final MessagesMessageAttachmentType getType() {
        return this.type;
    }

    public final AudioAudio getAudio() {
        return this.audio;
    }

    public final MessagesAudioMessage getAudioMessage() {
        return this.audioMessage;
    }

    public final CallsCall getCall() {
        return this.call;
    }

    public final DocsDoc getDoc() {
        return this.doc;
    }

    public final GiftsLayout getGift() {
        return this.gift;
    }

    public final MessagesGraffiti getGraffiti() {
        return this.graffiti;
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

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final BaseSticker getSticker() {
        return this.sticker;
    }

    public final StoriesStory getStory() {
        return this.story;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }

    public final WallWallpostFull getWall() {
        return this.wall;
    }

    public final WallWallComment getWallReply() {
        return this.wallReply;
    }

    public final PollsPoll getPoll() {
        return this.poll;
    }
}
