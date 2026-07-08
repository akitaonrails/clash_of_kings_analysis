package com.vk.sdk.api.video.dto;

import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BasePropertyExists;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VideoVideoImage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0014\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\nJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\fJ\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\fJJ\u0010\u0019\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u001aJ\u0013\u0010\u001b\u001a\u00020\u001c2\b\u0010\u001d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001e\u001a\u00020\u0007HÖ\u0001J\t\u0010\u001f\u001a\u00020\u0005HÖ\u0001R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000fR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u0011\u0010\fR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013¨\u0006 "}, d2 = {"Lcom/vk/sdk/api/video/dto/VideoVideoImage;", "", "withPadding", "Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "id", "", ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, "", "url", ViewHierarchyConstants.DIMENSION_WIDTH_KEY, "(Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;)V", "getHeight", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getId", "()Ljava/lang/String;", "getUrl", "getWidth", "getWithPadding", "()Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "component1", "component2", "component3", "component4", "component5", "copy", "(Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;)Lcom/vk/sdk/api/video/dto/VideoVideoImage;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class VideoVideoImage {

    @SerializedName(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)
    private final Integer height;

    @SerializedName("id")
    private final String id;

    @SerializedName("url")
    private final String url;

    @SerializedName(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)
    private final Integer width;

    @SerializedName("with_padding")
    private final BasePropertyExists withPadding;

    public VideoVideoImage() {
        this(null, null, null, null, null, 31, null);
    }

    public static /* synthetic */ VideoVideoImage copy$default(VideoVideoImage videoVideoImage, BasePropertyExists basePropertyExists, String str, Integer num, String str2, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            basePropertyExists = videoVideoImage.withPadding;
        }
        if ((i & 2) != 0) {
            str = videoVideoImage.id;
        }
        String str3 = str;
        if ((i & 4) != 0) {
            num = videoVideoImage.height;
        }
        Integer num3 = num;
        if ((i & 8) != 0) {
            str2 = videoVideoImage.url;
        }
        String str4 = str2;
        if ((i & 16) != 0) {
            num2 = videoVideoImage.width;
        }
        return videoVideoImage.copy(basePropertyExists, str3, num3, str4, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BasePropertyExists getWithPadding() {
        return this.withPadding;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getHeight() {
        return this.height;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getWidth() {
        return this.width;
    }

    public final VideoVideoImage copy(BasePropertyExists withPadding, String id, Integer height, String url, Integer width) {
        return new VideoVideoImage(withPadding, id, height, url, width);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof VideoVideoImage)) {
            return false;
        }
        VideoVideoImage videoVideoImage = (VideoVideoImage) other;
        return this.withPadding == videoVideoImage.withPadding && Intrinsics.areEqual(this.id, videoVideoImage.id) && Intrinsics.areEqual(this.height, videoVideoImage.height) && Intrinsics.areEqual(this.url, videoVideoImage.url) && Intrinsics.areEqual(this.width, videoVideoImage.width);
    }

    public int hashCode() {
        BasePropertyExists basePropertyExists = this.withPadding;
        int iHashCode = (basePropertyExists == null ? 0 : basePropertyExists.hashCode()) * 31;
        String str = this.id;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.height;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        String str2 = this.url;
        int iHashCode4 = (iHashCode3 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num2 = this.width;
        return iHashCode4 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "VideoVideoImage(withPadding=" + this.withPadding + ", id=" + this.id + ", height=" + this.height + ", url=" + this.url + ", width=" + this.width + ')';
    }

    public VideoVideoImage(BasePropertyExists basePropertyExists, String str, Integer num, String str2, Integer num2) {
        this.withPadding = basePropertyExists;
        this.id = str;
        this.height = num;
        this.url = str2;
        this.width = num2;
    }

    public /* synthetic */ VideoVideoImage(BasePropertyExists basePropertyExists, String str, Integer num, String str2, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : basePropertyExists, (i & 2) != 0 ? null : str, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : str2, (i & 16) != 0 ? null : num2);
    }

    public final BasePropertyExists getWithPadding() {
        return this.withPadding;
    }

    public final String getId() {
        return this.id;
    }

    public final Integer getHeight() {
        return this.height;
    }

    public final String getUrl() {
        return this.url;
    }

    public final Integer getWidth() {
        return this.width;
    }
}
