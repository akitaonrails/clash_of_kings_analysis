package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.audio.dto.AudioAudio;
import com.vk.sdk.api.base.dto.BaseLink;
import com.vk.sdk.api.docs.dto.DocsDoc;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.video.dto.VideoVideo;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesHistoryMessageAttachment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000T\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\"\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0085\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010\u0015J\t\u0010)\u001a\u00020\u0003HÆ\u0003J\u000b\u0010*\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010+\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u0010,\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010-\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010.\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010/\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00101\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0010HÆ\u0003J\u000b\u00103\u001a\u0004\u0018\u00010\rHÆ\u0003J\u008b\u0001\u00104\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\rHÆ\u0001J\u0013\u00105\u001a\u0002062\b\u00107\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00108\u001a\u000209HÖ\u0001J\t\u0010:\u001a\u00020;HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010\u001fR\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\"R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010\u001fR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010%R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010'R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010\u001f¨\u0006<"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachment;", "", "type", "Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachmentType;", "audio", "Lcom/vk/sdk/api/audio/dto/AudioAudio;", "audioMessage", "Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", "doc", "Lcom/vk/sdk/api/docs/dto/DocsDoc;", "graffiti", "Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;", "link", "Lcom/vk/sdk/api/base/dto/BaseLink;", "market", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "share", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "wall", "(Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachmentType;Lcom/vk/sdk/api/audio/dto/AudioAudio;Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;Lcom/vk/sdk/api/docs/dto/DocsDoc;Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Lcom/vk/sdk/api/base/dto/BaseLink;Lcom/vk/sdk/api/video/dto/VideoVideo;Lcom/vk/sdk/api/base/dto/BaseLink;)V", "getAudio", "()Lcom/vk/sdk/api/audio/dto/AudioAudio;", "getAudioMessage", "()Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", "getDoc", "()Lcom/vk/sdk/api/docs/dto/DocsDoc;", "getGraffiti", "()Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;", "getLink", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getMarket", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getShare", "getType", "()Lcom/vk/sdk/api/messages/dto/MessagesHistoryMessageAttachmentType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "getWall", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesHistoryMessageAttachment {

    @SerializedName("audio")
    private final AudioAudio audio;

    @SerializedName("audio_message")
    private final MessagesAudioMessage audioMessage;

    @SerializedName("doc")
    private final DocsDoc doc;

    @SerializedName("graffiti")
    private final MessagesGraffiti graffiti;

    @SerializedName("link")
    private final BaseLink link;

    @SerializedName("market")
    private final BaseLink market;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("share")
    private final BaseLink share;

    @SerializedName("type")
    private final MessagesHistoryMessageAttachmentType type;

    @SerializedName("video")
    private final VideoVideo video;

    @SerializedName("wall")
    private final BaseLink wall;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesHistoryMessageAttachmentType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final BaseLink getWall() {
        return this.wall;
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
    public final DocsDoc getDoc() {
        return this.doc;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final MessagesGraffiti getGraffiti() {
        return this.graffiti;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseLink getMarket() {
        return this.market;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final BaseLink getShare() {
        return this.share;
    }

    public final MessagesHistoryMessageAttachment copy(MessagesHistoryMessageAttachmentType type, AudioAudio audio, MessagesAudioMessage audioMessage, DocsDoc doc, MessagesGraffiti graffiti, BaseLink link, BaseLink market, PhotosPhoto photo, BaseLink share, VideoVideo video, BaseLink wall) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new MessagesHistoryMessageAttachment(type, audio, audioMessage, doc, graffiti, link, market, photo, share, video, wall);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesHistoryMessageAttachment)) {
            return false;
        }
        MessagesHistoryMessageAttachment messagesHistoryMessageAttachment = (MessagesHistoryMessageAttachment) other;
        return this.type == messagesHistoryMessageAttachment.type && Intrinsics.areEqual(this.audio, messagesHistoryMessageAttachment.audio) && Intrinsics.areEqual(this.audioMessage, messagesHistoryMessageAttachment.audioMessage) && Intrinsics.areEqual(this.doc, messagesHistoryMessageAttachment.doc) && Intrinsics.areEqual(this.graffiti, messagesHistoryMessageAttachment.graffiti) && Intrinsics.areEqual(this.link, messagesHistoryMessageAttachment.link) && Intrinsics.areEqual(this.market, messagesHistoryMessageAttachment.market) && Intrinsics.areEqual(this.photo, messagesHistoryMessageAttachment.photo) && Intrinsics.areEqual(this.share, messagesHistoryMessageAttachment.share) && Intrinsics.areEqual(this.video, messagesHistoryMessageAttachment.video) && Intrinsics.areEqual(this.wall, messagesHistoryMessageAttachment.wall);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        AudioAudio audioAudio = this.audio;
        int iHashCode2 = (iHashCode + (audioAudio == null ? 0 : audioAudio.hashCode())) * 31;
        MessagesAudioMessage messagesAudioMessage = this.audioMessage;
        int iHashCode3 = (iHashCode2 + (messagesAudioMessage == null ? 0 : messagesAudioMessage.hashCode())) * 31;
        DocsDoc docsDoc = this.doc;
        int iHashCode4 = (iHashCode3 + (docsDoc == null ? 0 : docsDoc.hashCode())) * 31;
        MessagesGraffiti messagesGraffiti = this.graffiti;
        int iHashCode5 = (iHashCode4 + (messagesGraffiti == null ? 0 : messagesGraffiti.hashCode())) * 31;
        BaseLink baseLink = this.link;
        int iHashCode6 = (iHashCode5 + (baseLink == null ? 0 : baseLink.hashCode())) * 31;
        BaseLink baseLink2 = this.market;
        int iHashCode7 = (iHashCode6 + (baseLink2 == null ? 0 : baseLink2.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode8 = (iHashCode7 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        BaseLink baseLink3 = this.share;
        int iHashCode9 = (iHashCode8 + (baseLink3 == null ? 0 : baseLink3.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        int iHashCode10 = (iHashCode9 + (videoVideo == null ? 0 : videoVideo.hashCode())) * 31;
        BaseLink baseLink4 = this.wall;
        return iHashCode10 + (baseLink4 != null ? baseLink4.hashCode() : 0);
    }

    public String toString() {
        return "MessagesHistoryMessageAttachment(type=" + this.type + ", audio=" + this.audio + ", audioMessage=" + this.audioMessage + ", doc=" + this.doc + ", graffiti=" + this.graffiti + ", link=" + this.link + ", market=" + this.market + ", photo=" + this.photo + ", share=" + this.share + ", video=" + this.video + ", wall=" + this.wall + ')';
    }

    public MessagesHistoryMessageAttachment(MessagesHistoryMessageAttachmentType type, AudioAudio audioAudio, MessagesAudioMessage messagesAudioMessage, DocsDoc docsDoc, MessagesGraffiti messagesGraffiti, BaseLink baseLink, BaseLink baseLink2, PhotosPhoto photosPhoto, BaseLink baseLink3, VideoVideo videoVideo, BaseLink baseLink4) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.audio = audioAudio;
        this.audioMessage = messagesAudioMessage;
        this.doc = docsDoc;
        this.graffiti = messagesGraffiti;
        this.link = baseLink;
        this.market = baseLink2;
        this.photo = photosPhoto;
        this.share = baseLink3;
        this.video = videoVideo;
        this.wall = baseLink4;
    }

    public /* synthetic */ MessagesHistoryMessageAttachment(MessagesHistoryMessageAttachmentType messagesHistoryMessageAttachmentType, AudioAudio audioAudio, MessagesAudioMessage messagesAudioMessage, DocsDoc docsDoc, MessagesGraffiti messagesGraffiti, BaseLink baseLink, BaseLink baseLink2, PhotosPhoto photosPhoto, BaseLink baseLink3, VideoVideo videoVideo, BaseLink baseLink4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesHistoryMessageAttachmentType, (i & 2) != 0 ? null : audioAudio, (i & 4) != 0 ? null : messagesAudioMessage, (i & 8) != 0 ? null : docsDoc, (i & 16) != 0 ? null : messagesGraffiti, (i & 32) != 0 ? null : baseLink, (i & 64) != 0 ? null : baseLink2, (i & 128) != 0 ? null : photosPhoto, (i & 256) != 0 ? null : baseLink3, (i & 512) != 0 ? null : videoVideo, (i & 1024) == 0 ? baseLink4 : null);
    }

    public final MessagesHistoryMessageAttachmentType getType() {
        return this.type;
    }

    public final AudioAudio getAudio() {
        return this.audio;
    }

    public final MessagesAudioMessage getAudioMessage() {
        return this.audioMessage;
    }

    public final DocsDoc getDoc() {
        return this.doc;
    }

    public final MessagesGraffiti getGraffiti() {
        return this.graffiti;
    }

    public final BaseLink getLink() {
        return this.link;
    }

    public final BaseLink getMarket() {
        return this.market;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final BaseLink getShare() {
        return this.share;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }

    public final BaseLink getWall() {
        return this.wall;
    }
}
