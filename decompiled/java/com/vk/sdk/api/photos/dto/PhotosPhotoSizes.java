package com.vk.sdk.api.photos.dto;

import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosPhotoSizes.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B1\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\nJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0007HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0005HÆ\u0003J=\u0010\u0018\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001d\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\t\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u000eR\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\f¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizes;", "", ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, "", "url", "", "type", "Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;", ViewHierarchyConstants.DIMENSION_WIDTH_KEY, "src", "(ILjava/lang/String;Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;ILjava/lang/String;)V", "getHeight", "()I", "getSrc", "()Ljava/lang/String;", "getType", "()Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;", "getUrl", "getWidth", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosPhotoSizes {

    @SerializedName(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)
    private final int height;

    @SerializedName("src")
    private final String src;

    @SerializedName("type")
    private final PhotosPhotoSizesType type;

    @SerializedName("url")
    private final String url;

    @SerializedName(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)
    private final int width;

    public static /* synthetic */ PhotosPhotoSizes copy$default(PhotosPhotoSizes photosPhotoSizes, int i, String str, PhotosPhotoSizesType photosPhotoSizesType, int i2, String str2, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = photosPhotoSizes.height;
        }
        if ((i3 & 2) != 0) {
            str = photosPhotoSizes.url;
        }
        String str3 = str;
        if ((i3 & 4) != 0) {
            photosPhotoSizesType = photosPhotoSizes.type;
        }
        PhotosPhotoSizesType photosPhotoSizesType2 = photosPhotoSizesType;
        if ((i3 & 8) != 0) {
            i2 = photosPhotoSizes.width;
        }
        int i4 = i2;
        if ((i3 & 16) != 0) {
            str2 = photosPhotoSizes.src;
        }
        return photosPhotoSizes.copy(i, str3, photosPhotoSizesType2, i4, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getHeight() {
        return this.height;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final PhotosPhotoSizesType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getWidth() {
        return this.width;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getSrc() {
        return this.src;
    }

    public final PhotosPhotoSizes copy(int height, String url, PhotosPhotoSizesType type, int width, String src) {
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(type, "type");
        return new PhotosPhotoSizes(height, url, type, width, src);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosPhotoSizes)) {
            return false;
        }
        PhotosPhotoSizes photosPhotoSizes = (PhotosPhotoSizes) other;
        return this.height == photosPhotoSizes.height && Intrinsics.areEqual(this.url, photosPhotoSizes.url) && this.type == photosPhotoSizes.type && this.width == photosPhotoSizes.width && Intrinsics.areEqual(this.src, photosPhotoSizes.src);
    }

    public int hashCode() {
        int iHashCode = ((((((this.height * 31) + this.url.hashCode()) * 31) + this.type.hashCode()) * 31) + this.width) * 31;
        String str = this.src;
        return iHashCode + (str == null ? 0 : str.hashCode());
    }

    public String toString() {
        return "PhotosPhotoSizes(height=" + this.height + ", url=" + this.url + ", type=" + this.type + ", width=" + this.width + ", src=" + this.src + ')';
    }

    public PhotosPhotoSizes(int i, String url, PhotosPhotoSizesType type, int i2, String str) {
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(type, "type");
        this.height = i;
        this.url = url;
        this.type = type;
        this.width = i2;
        this.src = str;
    }

    public /* synthetic */ PhotosPhotoSizes(int i, String str, PhotosPhotoSizesType photosPhotoSizesType, int i2, String str2, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, str, photosPhotoSizesType, i2, (i3 & 16) != 0 ? null : str2);
    }

    public final int getHeight() {
        return this.height;
    }

    public final String getUrl() {
        return this.url;
    }

    public final PhotosPhotoSizesType getType() {
        return this.type;
    }

    public final int getWidth() {
        return this.width;
    }

    public final String getSrc() {
        return this.src;
    }
}
