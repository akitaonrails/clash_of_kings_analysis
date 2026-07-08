package com.vk.sdk.api.docs.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DocsDocPreview.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\tHÆ\u0003J9\u0010\u0017\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001J\t\u0010\u001d\u001a\u00020\u001eHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012¨\u0006\u001f"}, d2 = {"Lcom/vk/sdk/api/docs/dto/DocsDocPreview;", "", "audioMsg", "Lcom/vk/sdk/api/docs/dto/DocsDocPreviewAudioMsg;", "graffiti", "Lcom/vk/sdk/api/docs/dto/DocsDocPreviewGraffiti;", "photo", "Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhoto;", "video", "Lcom/vk/sdk/api/docs/dto/DocsDocPreviewVideo;", "(Lcom/vk/sdk/api/docs/dto/DocsDocPreviewAudioMsg;Lcom/vk/sdk/api/docs/dto/DocsDocPreviewGraffiti;Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhoto;Lcom/vk/sdk/api/docs/dto/DocsDocPreviewVideo;)V", "getAudioMsg", "()Lcom/vk/sdk/api/docs/dto/DocsDocPreviewAudioMsg;", "getGraffiti", "()Lcom/vk/sdk/api/docs/dto/DocsDocPreviewGraffiti;", "getPhoto", "()Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhoto;", "getVideo", "()Lcom/vk/sdk/api/docs/dto/DocsDocPreviewVideo;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DocsDocPreview {

    @SerializedName("audio_msg")
    private final DocsDocPreviewAudioMsg audioMsg;

    @SerializedName("graffiti")
    private final DocsDocPreviewGraffiti graffiti;

    @SerializedName("photo")
    private final DocsDocPreviewPhoto photo;

    @SerializedName("video")
    private final DocsDocPreviewVideo video;

    public DocsDocPreview() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ DocsDocPreview copy$default(DocsDocPreview docsDocPreview, DocsDocPreviewAudioMsg docsDocPreviewAudioMsg, DocsDocPreviewGraffiti docsDocPreviewGraffiti, DocsDocPreviewPhoto docsDocPreviewPhoto, DocsDocPreviewVideo docsDocPreviewVideo, int i, Object obj) {
        if ((i & 1) != 0) {
            docsDocPreviewAudioMsg = docsDocPreview.audioMsg;
        }
        if ((i & 2) != 0) {
            docsDocPreviewGraffiti = docsDocPreview.graffiti;
        }
        if ((i & 4) != 0) {
            docsDocPreviewPhoto = docsDocPreview.photo;
        }
        if ((i & 8) != 0) {
            docsDocPreviewVideo = docsDocPreview.video;
        }
        return docsDocPreview.copy(docsDocPreviewAudioMsg, docsDocPreviewGraffiti, docsDocPreviewPhoto, docsDocPreviewVideo);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final DocsDocPreviewAudioMsg getAudioMsg() {
        return this.audioMsg;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final DocsDocPreviewGraffiti getGraffiti() {
        return this.graffiti;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final DocsDocPreviewPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final DocsDocPreviewVideo getVideo() {
        return this.video;
    }

    public final DocsDocPreview copy(DocsDocPreviewAudioMsg audioMsg, DocsDocPreviewGraffiti graffiti, DocsDocPreviewPhoto photo, DocsDocPreviewVideo video) {
        return new DocsDocPreview(audioMsg, graffiti, photo, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DocsDocPreview)) {
            return false;
        }
        DocsDocPreview docsDocPreview = (DocsDocPreview) other;
        return Intrinsics.areEqual(this.audioMsg, docsDocPreview.audioMsg) && Intrinsics.areEqual(this.graffiti, docsDocPreview.graffiti) && Intrinsics.areEqual(this.photo, docsDocPreview.photo) && Intrinsics.areEqual(this.video, docsDocPreview.video);
    }

    public int hashCode() {
        DocsDocPreviewAudioMsg docsDocPreviewAudioMsg = this.audioMsg;
        int iHashCode = (docsDocPreviewAudioMsg == null ? 0 : docsDocPreviewAudioMsg.hashCode()) * 31;
        DocsDocPreviewGraffiti docsDocPreviewGraffiti = this.graffiti;
        int iHashCode2 = (iHashCode + (docsDocPreviewGraffiti == null ? 0 : docsDocPreviewGraffiti.hashCode())) * 31;
        DocsDocPreviewPhoto docsDocPreviewPhoto = this.photo;
        int iHashCode3 = (iHashCode2 + (docsDocPreviewPhoto == null ? 0 : docsDocPreviewPhoto.hashCode())) * 31;
        DocsDocPreviewVideo docsDocPreviewVideo = this.video;
        return iHashCode3 + (docsDocPreviewVideo != null ? docsDocPreviewVideo.hashCode() : 0);
    }

    public String toString() {
        return "DocsDocPreview(audioMsg=" + this.audioMsg + ", graffiti=" + this.graffiti + ", photo=" + this.photo + ", video=" + this.video + ')';
    }

    public DocsDocPreview(DocsDocPreviewAudioMsg docsDocPreviewAudioMsg, DocsDocPreviewGraffiti docsDocPreviewGraffiti, DocsDocPreviewPhoto docsDocPreviewPhoto, DocsDocPreviewVideo docsDocPreviewVideo) {
        this.audioMsg = docsDocPreviewAudioMsg;
        this.graffiti = docsDocPreviewGraffiti;
        this.photo = docsDocPreviewPhoto;
        this.video = docsDocPreviewVideo;
    }

    public /* synthetic */ DocsDocPreview(DocsDocPreviewAudioMsg docsDocPreviewAudioMsg, DocsDocPreviewGraffiti docsDocPreviewGraffiti, DocsDocPreviewPhoto docsDocPreviewPhoto, DocsDocPreviewVideo docsDocPreviewVideo, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : docsDocPreviewAudioMsg, (i & 2) != 0 ? null : docsDocPreviewGraffiti, (i & 4) != 0 ? null : docsDocPreviewPhoto, (i & 8) != 0 ? null : docsDocPreviewVideo);
    }

    public final DocsDocPreviewAudioMsg getAudioMsg() {
        return this.audioMsg;
    }

    public final DocsDocPreviewGraffiti getGraffiti() {
        return this.graffiti;
    }

    public final DocsDocPreviewPhoto getPhoto() {
        return this.photo;
    }

    public final DocsDocPreviewVideo getVideo() {
        return this.video;
    }
}
