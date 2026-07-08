package com.vk.sdk.api.docs.dto;

import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.photos.dto.PhotosPhotoSizesType;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DocsDocPreviewPhotoSizes.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B%\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\u0006\u0010\u0007\u001a\u00020\b¢\u0006\u0002\u0010\tJ\t\u0010\u0011\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0014\u001a\u00020\bHÆ\u0003J1\u0010\u0015\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\b\b\u0002\u0010\u0007\u001a\u00020\bHÆ\u0001J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u0005HÖ\u0001J\t\u0010\u001a\u001a\u00020\u0003HÖ\u0001R\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000b¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhotoSizes;", "", "src", "", ViewHierarchyConstants.DIMENSION_WIDTH_KEY, "", ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, "type", "Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;", "(Ljava/lang/String;IILcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;)V", "getHeight", "()I", "getSrc", "()Ljava/lang/String;", "getType", "()Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizesType;", "getWidth", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DocsDocPreviewPhotoSizes {

    @SerializedName(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)
    private final int height;

    @SerializedName("src")
    private final String src;

    @SerializedName("type")
    private final PhotosPhotoSizesType type;

    @SerializedName(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)
    private final int width;

    public static /* synthetic */ DocsDocPreviewPhotoSizes copy$default(DocsDocPreviewPhotoSizes docsDocPreviewPhotoSizes, String str, int i, int i2, PhotosPhotoSizesType photosPhotoSizesType, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            str = docsDocPreviewPhotoSizes.src;
        }
        if ((i3 & 2) != 0) {
            i = docsDocPreviewPhotoSizes.width;
        }
        if ((i3 & 4) != 0) {
            i2 = docsDocPreviewPhotoSizes.height;
        }
        if ((i3 & 8) != 0) {
            photosPhotoSizesType = docsDocPreviewPhotoSizes.type;
        }
        return docsDocPreviewPhotoSizes.copy(str, i, i2, photosPhotoSizesType);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getSrc() {
        return this.src;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getWidth() {
        return this.width;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getHeight() {
        return this.height;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final PhotosPhotoSizesType getType() {
        return this.type;
    }

    public final DocsDocPreviewPhotoSizes copy(String src, int width, int height, PhotosPhotoSizesType type) {
        Intrinsics.checkNotNullParameter(src, "src");
        Intrinsics.checkNotNullParameter(type, "type");
        return new DocsDocPreviewPhotoSizes(src, width, height, type);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DocsDocPreviewPhotoSizes)) {
            return false;
        }
        DocsDocPreviewPhotoSizes docsDocPreviewPhotoSizes = (DocsDocPreviewPhotoSizes) other;
        return Intrinsics.areEqual(this.src, docsDocPreviewPhotoSizes.src) && this.width == docsDocPreviewPhotoSizes.width && this.height == docsDocPreviewPhotoSizes.height && this.type == docsDocPreviewPhotoSizes.type;
    }

    public int hashCode() {
        return (((((this.src.hashCode() * 31) + this.width) * 31) + this.height) * 31) + this.type.hashCode();
    }

    public String toString() {
        return "DocsDocPreviewPhotoSizes(src=" + this.src + ", width=" + this.width + ", height=" + this.height + ", type=" + this.type + ')';
    }

    public DocsDocPreviewPhotoSizes(String src, int i, int i2, PhotosPhotoSizesType type) {
        Intrinsics.checkNotNullParameter(src, "src");
        Intrinsics.checkNotNullParameter(type, "type");
        this.src = src;
        this.width = i;
        this.height = i2;
        this.type = type;
    }

    public final String getSrc() {
        return this.src;
    }

    public final int getWidth() {
        return this.width;
    }

    public final int getHeight() {
        return this.height;
    }

    public final PhotosPhotoSizesType getType() {
        return this.type;
    }
}
