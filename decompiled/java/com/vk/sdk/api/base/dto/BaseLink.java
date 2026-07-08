package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.link.dto.LinkTargetObject;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.video.dto.VideoVideo;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseLink.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000R\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b.\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001BÁ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a¢\u0006\u0002\u0010\u001bJ\t\u00104\u001a\u00020\u0003HÆ\u0003J\u000b\u00105\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u00106\u001a\u0004\u0018\u00010\u0012HÆ\u0003J\u000b\u00107\u001a\u0004\u0018\u00010\u0014HÆ\u0003J\u000b\u00108\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u00109\u001a\u0004\u0018\u00010\u0017HÆ\u0003J\u0010\u0010:\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010$J\u000b\u0010;\u001a\u0004\u0018\u00010\u001aHÆ\u0003J\u000b\u0010<\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010=\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010>\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010?\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010@\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010A\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010$J\u000b\u0010B\u001a\u0004\u0018\u00010\u000eHÆ\u0003J\u000b\u0010C\u001a\u0004\u0018\u00010\u0003HÆ\u0003JÌ\u0001\u0010D\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001aHÆ\u0001¢\u0006\u0002\u0010EJ\u0013\u0010F\u001a\u00020\f2\b\u0010G\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010H\u001a\u00020IHÖ\u0001J\t\u0010J\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010!R\u0018\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010!R\u0018\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010!R\u001a\u0010\u0018\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010%\u001a\u0004\b\u0018\u0010$R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010%\u001a\u0004\b\u000b\u0010$R\u0018\u0010\r\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010'R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010!R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010!R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010+R\u0018\u0010\u0013\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u0010!R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u0010!R\u0018\u0010\u0019\u001a\u0004\u0018\u00010\u001a8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u00103¨\u0006K"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseLink;", "", "url", "", "application", "Lcom/vk/sdk/api/base/dto/BaseLinkApplication;", "button", "Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "caption", "description", "id", "isFavorite", "", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "previewPage", "previewUrl", "product", "Lcom/vk/sdk/api/base/dto/BaseLinkProduct;", "rating", "Lcom/vk/sdk/api/base/dto/BaseLinkRating;", "title", "targetObject", "Lcom/vk/sdk/api/link/dto/LinkTargetObject;", "isExternal", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "(Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkApplication;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkProduct;Lcom/vk/sdk/api/base/dto/BaseLinkRating;Ljava/lang/String;Lcom/vk/sdk/api/link/dto/LinkTargetObject;Ljava/lang/Boolean;Lcom/vk/sdk/api/video/dto/VideoVideo;)V", "getApplication", "()Lcom/vk/sdk/api/base/dto/BaseLinkApplication;", "getButton", "()Lcom/vk/sdk/api/base/dto/BaseLinkButton;", "getCaption", "()Ljava/lang/String;", "getDescription", "getId", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getPreviewPage", "getPreviewUrl", "getProduct", "()Lcom/vk/sdk/api/base/dto/BaseLinkProduct;", "getRating", "()Lcom/vk/sdk/api/base/dto/BaseLinkRating;", "getTargetObject", "()Lcom/vk/sdk/api/link/dto/LinkTargetObject;", "getTitle", "getUrl", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkApplication;Lcom/vk/sdk/api/base/dto/BaseLinkButton;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLinkProduct;Lcom/vk/sdk/api/base/dto/BaseLinkRating;Ljava/lang/String;Lcom/vk/sdk/api/link/dto/LinkTargetObject;Ljava/lang/Boolean;Lcom/vk/sdk/api/video/dto/VideoVideo;)Lcom/vk/sdk/api/base/dto/BaseLink;", "equals", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseLink {

    @SerializedName("application")
    private final BaseLinkApplication application;

    @SerializedName("button")
    private final BaseLinkButton button;

    @SerializedName("caption")
    private final String caption;

    @SerializedName("description")
    private final String description;

    @SerializedName("id")
    private final String id;

    @SerializedName("is_external")
    private final Boolean isExternal;

    @SerializedName("is_favorite")
    private final Boolean isFavorite;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("preview_page")
    private final String previewPage;

    @SerializedName("preview_url")
    private final String previewUrl;

    @SerializedName("product")
    private final BaseLinkProduct product;

    @SerializedName("rating")
    private final BaseLinkRating rating;

    @SerializedName("target_object")
    private final LinkTargetObject targetObject;

    @SerializedName("title")
    private final String title;

    @SerializedName("url")
    private final String url;

    @SerializedName("video")
    private final VideoVideo video;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getPreviewUrl() {
        return this.previewUrl;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final BaseLinkProduct getProduct() {
        return this.product;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseLinkRating getRating() {
        return this.rating;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final LinkTargetObject getTargetObject() {
        return this.targetObject;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Boolean getIsExternal() {
        return this.isExternal;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final BaseLinkApplication getApplication() {
        return this.application;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BaseLinkButton getButton() {
        return this.button;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getCaption() {
        return this.caption;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getIsFavorite() {
        return this.isFavorite;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getPreviewPage() {
        return this.previewPage;
    }

    public final BaseLink copy(String url, BaseLinkApplication application, BaseLinkButton button, String caption, String description, String id, Boolean isFavorite, PhotosPhoto photo, String previewPage, String previewUrl, BaseLinkProduct product, BaseLinkRating rating, String title, LinkTargetObject targetObject, Boolean isExternal, VideoVideo video) {
        Intrinsics.checkNotNullParameter(url, "url");
        return new BaseLink(url, application, button, caption, description, id, isFavorite, photo, previewPage, previewUrl, product, rating, title, targetObject, isExternal, video);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseLink)) {
            return false;
        }
        BaseLink baseLink = (BaseLink) other;
        return Intrinsics.areEqual(this.url, baseLink.url) && Intrinsics.areEqual(this.application, baseLink.application) && Intrinsics.areEqual(this.button, baseLink.button) && Intrinsics.areEqual(this.caption, baseLink.caption) && Intrinsics.areEqual(this.description, baseLink.description) && Intrinsics.areEqual(this.id, baseLink.id) && Intrinsics.areEqual(this.isFavorite, baseLink.isFavorite) && Intrinsics.areEqual(this.photo, baseLink.photo) && Intrinsics.areEqual(this.previewPage, baseLink.previewPage) && Intrinsics.areEqual(this.previewUrl, baseLink.previewUrl) && Intrinsics.areEqual(this.product, baseLink.product) && Intrinsics.areEqual(this.rating, baseLink.rating) && Intrinsics.areEqual(this.title, baseLink.title) && Intrinsics.areEqual(this.targetObject, baseLink.targetObject) && Intrinsics.areEqual(this.isExternal, baseLink.isExternal) && Intrinsics.areEqual(this.video, baseLink.video);
    }

    public int hashCode() {
        int iHashCode = this.url.hashCode() * 31;
        BaseLinkApplication baseLinkApplication = this.application;
        int iHashCode2 = (iHashCode + (baseLinkApplication == null ? 0 : baseLinkApplication.hashCode())) * 31;
        BaseLinkButton baseLinkButton = this.button;
        int iHashCode3 = (iHashCode2 + (baseLinkButton == null ? 0 : baseLinkButton.hashCode())) * 31;
        String str = this.caption;
        int iHashCode4 = (iHashCode3 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.description;
        int iHashCode5 = (iHashCode4 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.id;
        int iHashCode6 = (iHashCode5 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Boolean bool = this.isFavorite;
        int iHashCode7 = (iHashCode6 + (bool == null ? 0 : bool.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode8 = (iHashCode7 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        String str4 = this.previewPage;
        int iHashCode9 = (iHashCode8 + (str4 == null ? 0 : str4.hashCode())) * 31;
        String str5 = this.previewUrl;
        int iHashCode10 = (iHashCode9 + (str5 == null ? 0 : str5.hashCode())) * 31;
        BaseLinkProduct baseLinkProduct = this.product;
        int iHashCode11 = (iHashCode10 + (baseLinkProduct == null ? 0 : baseLinkProduct.hashCode())) * 31;
        BaseLinkRating baseLinkRating = this.rating;
        int iHashCode12 = (iHashCode11 + (baseLinkRating == null ? 0 : baseLinkRating.hashCode())) * 31;
        String str6 = this.title;
        int iHashCode13 = (iHashCode12 + (str6 == null ? 0 : str6.hashCode())) * 31;
        LinkTargetObject linkTargetObject = this.targetObject;
        int iHashCode14 = (iHashCode13 + (linkTargetObject == null ? 0 : linkTargetObject.hashCode())) * 31;
        Boolean bool2 = this.isExternal;
        int iHashCode15 = (iHashCode14 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        return iHashCode15 + (videoVideo != null ? videoVideo.hashCode() : 0);
    }

    public String toString() {
        return "BaseLink(url=" + this.url + ", application=" + this.application + ", button=" + this.button + ", caption=" + this.caption + ", description=" + this.description + ", id=" + this.id + ", isFavorite=" + this.isFavorite + ", photo=" + this.photo + ", previewPage=" + this.previewPage + ", previewUrl=" + this.previewUrl + ", product=" + this.product + ", rating=" + this.rating + ", title=" + this.title + ", targetObject=" + this.targetObject + ", isExternal=" + this.isExternal + ", video=" + this.video + ')';
    }

    public BaseLink(String url, BaseLinkApplication baseLinkApplication, BaseLinkButton baseLinkButton, String str, String str2, String str3, Boolean bool, PhotosPhoto photosPhoto, String str4, String str5, BaseLinkProduct baseLinkProduct, BaseLinkRating baseLinkRating, String str6, LinkTargetObject linkTargetObject, Boolean bool2, VideoVideo videoVideo) {
        Intrinsics.checkNotNullParameter(url, "url");
        this.url = url;
        this.application = baseLinkApplication;
        this.button = baseLinkButton;
        this.caption = str;
        this.description = str2;
        this.id = str3;
        this.isFavorite = bool;
        this.photo = photosPhoto;
        this.previewPage = str4;
        this.previewUrl = str5;
        this.product = baseLinkProduct;
        this.rating = baseLinkRating;
        this.title = str6;
        this.targetObject = linkTargetObject;
        this.isExternal = bool2;
        this.video = videoVideo;
    }

    public /* synthetic */ BaseLink(String str, BaseLinkApplication baseLinkApplication, BaseLinkButton baseLinkButton, String str2, String str3, String str4, Boolean bool, PhotosPhoto photosPhoto, String str5, String str6, BaseLinkProduct baseLinkProduct, BaseLinkRating baseLinkRating, String str7, LinkTargetObject linkTargetObject, Boolean bool2, VideoVideo videoVideo, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, (i & 2) != 0 ? null : baseLinkApplication, (i & 4) != 0 ? null : baseLinkButton, (i & 8) != 0 ? null : str2, (i & 16) != 0 ? null : str3, (i & 32) != 0 ? null : str4, (i & 64) != 0 ? null : bool, (i & 128) != 0 ? null : photosPhoto, (i & 256) != 0 ? null : str5, (i & 512) != 0 ? null : str6, (i & 1024) != 0 ? null : baseLinkProduct, (i & 2048) != 0 ? null : baseLinkRating, (i & 4096) != 0 ? null : str7, (i & 8192) != 0 ? null : linkTargetObject, (i & 16384) != 0 ? null : bool2, (i & 32768) == 0 ? videoVideo : null);
    }

    public final String getUrl() {
        return this.url;
    }

    public final BaseLinkApplication getApplication() {
        return this.application;
    }

    public final BaseLinkButton getButton() {
        return this.button;
    }

    public final String getCaption() {
        return this.caption;
    }

    public final String getDescription() {
        return this.description;
    }

    public final String getId() {
        return this.id;
    }

    public final Boolean isFavorite() {
        return this.isFavorite;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final String getPreviewPage() {
        return this.previewPage;
    }

    public final String getPreviewUrl() {
        return this.previewUrl;
    }

    public final BaseLinkProduct getProduct() {
        return this.product;
    }

    public final BaseLinkRating getRating() {
        return this.rating;
    }

    public final String getTitle() {
        return this.title;
    }

    public final LinkTargetObject getTargetObject() {
        return this.targetObject;
    }

    public final Boolean isExternal() {
        return this.isExternal;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }
}
