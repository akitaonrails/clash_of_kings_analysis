package com.vk.sdk.api.photos.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosPhotoUpload.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\nJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0007HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0007HÆ\u0003J?\u0010\u0018\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001d\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\t\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u000eR\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0010¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosPhotoUpload;", "", "albumId", "", "uploadUrl", "", "userId", "Lcom/vk/dto/common/id/UserId;", "fallbackUploadUrl", "groupId", "(ILjava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;)V", "getAlbumId", "()I", "getFallbackUploadUrl", "()Ljava/lang/String;", "getGroupId", "()Lcom/vk/dto/common/id/UserId;", "getUploadUrl", "getUserId", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosPhotoUpload {

    @SerializedName("album_id")
    private final int albumId;

    @SerializedName("fallback_upload_url")
    private final String fallbackUploadUrl;

    @SerializedName(FirebaseAnalytics.Param.GROUP_ID)
    private final UserId groupId;

    @SerializedName("upload_url")
    private final String uploadUrl;

    @SerializedName("user_id")
    private final UserId userId;

    public static /* synthetic */ PhotosPhotoUpload copy$default(PhotosPhotoUpload photosPhotoUpload, int i, String str, UserId userId, String str2, UserId userId2, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = photosPhotoUpload.albumId;
        }
        if ((i2 & 2) != 0) {
            str = photosPhotoUpload.uploadUrl;
        }
        String str3 = str;
        if ((i2 & 4) != 0) {
            userId = photosPhotoUpload.userId;
        }
        UserId userId3 = userId;
        if ((i2 & 8) != 0) {
            str2 = photosPhotoUpload.fallbackUploadUrl;
        }
        String str4 = str2;
        if ((i2 & 16) != 0) {
            userId2 = photosPhotoUpload.groupId;
        }
        return photosPhotoUpload.copy(i, str3, userId3, str4, userId2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAlbumId() {
        return this.albumId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getUploadUrl() {
        return this.uploadUrl;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getFallbackUploadUrl() {
        return this.fallbackUploadUrl;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final UserId getGroupId() {
        return this.groupId;
    }

    public final PhotosPhotoUpload copy(int albumId, String uploadUrl, UserId userId, String fallbackUploadUrl, UserId groupId) {
        Intrinsics.checkNotNullParameter(uploadUrl, "uploadUrl");
        Intrinsics.checkNotNullParameter(userId, "userId");
        return new PhotosPhotoUpload(albumId, uploadUrl, userId, fallbackUploadUrl, groupId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosPhotoUpload)) {
            return false;
        }
        PhotosPhotoUpload photosPhotoUpload = (PhotosPhotoUpload) other;
        return this.albumId == photosPhotoUpload.albumId && Intrinsics.areEqual(this.uploadUrl, photosPhotoUpload.uploadUrl) && Intrinsics.areEqual(this.userId, photosPhotoUpload.userId) && Intrinsics.areEqual(this.fallbackUploadUrl, photosPhotoUpload.fallbackUploadUrl) && Intrinsics.areEqual(this.groupId, photosPhotoUpload.groupId);
    }

    public int hashCode() {
        int iHashCode = ((((this.albumId * 31) + this.uploadUrl.hashCode()) * 31) + this.userId.hashCode()) * 31;
        String str = this.fallbackUploadUrl;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        UserId userId = this.groupId;
        return iHashCode2 + (userId != null ? userId.hashCode() : 0);
    }

    public String toString() {
        return "PhotosPhotoUpload(albumId=" + this.albumId + ", uploadUrl=" + this.uploadUrl + ", userId=" + this.userId + ", fallbackUploadUrl=" + this.fallbackUploadUrl + ", groupId=" + this.groupId + ')';
    }

    public PhotosPhotoUpload(int i, String uploadUrl, UserId userId, String str, UserId userId2) {
        Intrinsics.checkNotNullParameter(uploadUrl, "uploadUrl");
        Intrinsics.checkNotNullParameter(userId, "userId");
        this.albumId = i;
        this.uploadUrl = uploadUrl;
        this.userId = userId;
        this.fallbackUploadUrl = str;
        this.groupId = userId2;
    }

    public /* synthetic */ PhotosPhotoUpload(int i, String str, UserId userId, String str2, UserId userId2, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, str, userId, (i2 & 8) != 0 ? null : str2, (i2 & 16) != 0 ? null : userId2);
    }

    public final int getAlbumId() {
        return this.albumId;
    }

    public final String getUploadUrl() {
        return this.uploadUrl;
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final String getFallbackUploadUrl() {
        return this.fallbackUploadUrl;
    }

    public final UserId getGroupId() {
        return this.groupId;
    }
}
