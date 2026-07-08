package com.vk.sdk.api.photos.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosPhotoAlbumFull.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000>\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b+\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u009b\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\t\u0012\u0006\u0010\n\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t\u0012\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\f¢\u0006\u0002\u0010\u0016J\t\u0010,\u001a\u00020\u0003HÆ\u0003J\u0011\u0010-\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u0010HÆ\u0003J\u0010\u0010.\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010%J\u000b\u0010/\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u00101\u001a\u0004\u0018\u00010\fHÆ\u0003J\t\u00102\u001a\u00020\u0003HÆ\u0003J\t\u00103\u001a\u00020\u0006HÆ\u0003J\t\u00104\u001a\u00020\u0003HÆ\u0003J\t\u00105\u001a\u00020\tHÆ\u0003J\t\u00106\u001a\u00020\u0003HÆ\u0003J\u000b\u00107\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u00108\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u00109\u001a\u0004\u0018\u00010\tHÆ\u0003J°\u0001\u0010:\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\t2\b\b\u0002\u0010\n\u001a\u00020\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u00102\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\fHÆ\u0001¢\u0006\u0002\u0010;J\u0013\u0010<\u001a\u00020=2\b\u0010>\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010?\u001a\u00020\u0003HÖ\u0001J\t\u0010@\u001a\u00020\tHÖ\u0001R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0018R\u0018\u0010\r\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0018R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001bR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\u001bR\u001e\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0011\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#R\u001a\u0010\u0012\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010&\u001a\u0004\b$\u0010%R\u0018\u0010\u0013\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010\u0018R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010\u001dR\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010\u001dR\u0016\u0010\n\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010\u001bR\u0018\u0010\u0015\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010\u0018¨\u0006A"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosPhotoAlbumFull;", "", "created", "", "id", "ownerId", "Lcom/vk/dto/common/id/UserId;", "size", "title", "", "updated", "canUpload", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "commentsDisabled", "description", "sizes", "", "Lcom/vk/sdk/api/photos/dto/PhotosPhotoSizes;", "thumbId", "thumbIsLast", "thumbSrc", "uploadByAdminsOnly", "(IILcom/vk/dto/common/id/UserId;ILjava/lang/String;ILcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/util/List;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "getCanUpload", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCommentsDisabled", "getCreated", "()I", "getDescription", "()Ljava/lang/String;", "getId", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getSize", "getSizes", "()Ljava/util/List;", "getThumbId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getThumbIsLast", "getThumbSrc", "getTitle", "getUpdated", "getUploadByAdminsOnly", "component1", "component10", "component11", "component12", "component13", "component14", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IILcom/vk/dto/common/id/UserId;ILjava/lang/String;ILcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/util/List;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)Lcom/vk/sdk/api/photos/dto/PhotosPhotoAlbumFull;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosPhotoAlbumFull {

    @SerializedName("can_upload")
    private final BaseBoolInt canUpload;

    @SerializedName("comments_disabled")
    private final BaseBoolInt commentsDisabled;

    @SerializedName("created")
    private final int created;

    @SerializedName("description")
    private final String description;

    @SerializedName("id")
    private final int id;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("size")
    private final int size;

    @SerializedName("sizes")
    private final List<PhotosPhotoSizes> sizes;

    @SerializedName("thumb_id")
    private final Integer thumbId;

    @SerializedName("thumb_is_last")
    private final BaseBoolInt thumbIsLast;

    @SerializedName("thumb_src")
    private final String thumbSrc;

    @SerializedName("title")
    private final String title;

    @SerializedName("updated")
    private final int updated;

    @SerializedName("upload_by_admins_only")
    private final BaseBoolInt uploadByAdminsOnly;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCreated() {
        return this.created;
    }

    public final List<PhotosPhotoSizes> component10() {
        return this.sizes;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getThumbId() {
        return this.thumbId;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseBoolInt getThumbIsLast() {
        return this.thumbIsLast;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getThumbSrc() {
        return this.thumbSrc;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final BaseBoolInt getUploadByAdminsOnly() {
        return this.uploadByAdminsOnly;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getSize() {
        return this.size;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final int getUpdated() {
        return this.updated;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseBoolInt getCanUpload() {
        return this.canUpload;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final BaseBoolInt getCommentsDisabled() {
        return this.commentsDisabled;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    public final PhotosPhotoAlbumFull copy(int created, int id, UserId ownerId, int size, String title, int updated, BaseBoolInt canUpload, BaseBoolInt commentsDisabled, String description, List<PhotosPhotoSizes> sizes, Integer thumbId, BaseBoolInt thumbIsLast, String thumbSrc, BaseBoolInt uploadByAdminsOnly) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        return new PhotosPhotoAlbumFull(created, id, ownerId, size, title, updated, canUpload, commentsDisabled, description, sizes, thumbId, thumbIsLast, thumbSrc, uploadByAdminsOnly);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosPhotoAlbumFull)) {
            return false;
        }
        PhotosPhotoAlbumFull photosPhotoAlbumFull = (PhotosPhotoAlbumFull) other;
        return this.created == photosPhotoAlbumFull.created && this.id == photosPhotoAlbumFull.id && Intrinsics.areEqual(this.ownerId, photosPhotoAlbumFull.ownerId) && this.size == photosPhotoAlbumFull.size && Intrinsics.areEqual(this.title, photosPhotoAlbumFull.title) && this.updated == photosPhotoAlbumFull.updated && this.canUpload == photosPhotoAlbumFull.canUpload && this.commentsDisabled == photosPhotoAlbumFull.commentsDisabled && Intrinsics.areEqual(this.description, photosPhotoAlbumFull.description) && Intrinsics.areEqual(this.sizes, photosPhotoAlbumFull.sizes) && Intrinsics.areEqual(this.thumbId, photosPhotoAlbumFull.thumbId) && this.thumbIsLast == photosPhotoAlbumFull.thumbIsLast && Intrinsics.areEqual(this.thumbSrc, photosPhotoAlbumFull.thumbSrc) && this.uploadByAdminsOnly == photosPhotoAlbumFull.uploadByAdminsOnly;
    }

    public int hashCode() {
        int iHashCode = ((((((((((this.created * 31) + this.id) * 31) + this.ownerId.hashCode()) * 31) + this.size) * 31) + this.title.hashCode()) * 31) + this.updated) * 31;
        BaseBoolInt baseBoolInt = this.canUpload;
        int iHashCode2 = (iHashCode + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.commentsDisabled;
        int iHashCode3 = (iHashCode2 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        String str = this.description;
        int iHashCode4 = (iHashCode3 + (str == null ? 0 : str.hashCode())) * 31;
        List<PhotosPhotoSizes> list = this.sizes;
        int iHashCode5 = (iHashCode4 + (list == null ? 0 : list.hashCode())) * 31;
        Integer num = this.thumbId;
        int iHashCode6 = (iHashCode5 + (num == null ? 0 : num.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.thumbIsLast;
        int iHashCode7 = (iHashCode6 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        String str2 = this.thumbSrc;
        int iHashCode8 = (iHashCode7 + (str2 == null ? 0 : str2.hashCode())) * 31;
        BaseBoolInt baseBoolInt4 = this.uploadByAdminsOnly;
        return iHashCode8 + (baseBoolInt4 != null ? baseBoolInt4.hashCode() : 0);
    }

    public String toString() {
        return "PhotosPhotoAlbumFull(created=" + this.created + ", id=" + this.id + ", ownerId=" + this.ownerId + ", size=" + this.size + ", title=" + this.title + ", updated=" + this.updated + ", canUpload=" + this.canUpload + ", commentsDisabled=" + this.commentsDisabled + ", description=" + this.description + ", sizes=" + this.sizes + ", thumbId=" + this.thumbId + ", thumbIsLast=" + this.thumbIsLast + ", thumbSrc=" + this.thumbSrc + ", uploadByAdminsOnly=" + this.uploadByAdminsOnly + ')';
    }

    public PhotosPhotoAlbumFull(int i, int i2, UserId ownerId, int i3, String title, int i4, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str, List<PhotosPhotoSizes> list, Integer num, BaseBoolInt baseBoolInt3, String str2, BaseBoolInt baseBoolInt4) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        this.created = i;
        this.id = i2;
        this.ownerId = ownerId;
        this.size = i3;
        this.title = title;
        this.updated = i4;
        this.canUpload = baseBoolInt;
        this.commentsDisabled = baseBoolInt2;
        this.description = str;
        this.sizes = list;
        this.thumbId = num;
        this.thumbIsLast = baseBoolInt3;
        this.thumbSrc = str2;
        this.uploadByAdminsOnly = baseBoolInt4;
    }

    public /* synthetic */ PhotosPhotoAlbumFull(int i, int i2, UserId userId, int i3, String str, int i4, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str2, List list, Integer num, BaseBoolInt baseBoolInt3, String str3, BaseBoolInt baseBoolInt4, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, userId, i3, str, i4, (i5 & 64) != 0 ? null : baseBoolInt, (i5 & 128) != 0 ? null : baseBoolInt2, (i5 & 256) != 0 ? null : str2, (i5 & 512) != 0 ? null : list, (i5 & 1024) != 0 ? null : num, (i5 & 2048) != 0 ? null : baseBoolInt3, (i5 & 4096) != 0 ? null : str3, (i5 & 8192) != 0 ? null : baseBoolInt4);
    }

    public final int getCreated() {
        return this.created;
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final int getSize() {
        return this.size;
    }

    public final String getTitle() {
        return this.title;
    }

    public final int getUpdated() {
        return this.updated;
    }

    public final BaseBoolInt getCanUpload() {
        return this.canUpload;
    }

    public final BaseBoolInt getCommentsDisabled() {
        return this.commentsDisabled;
    }

    public final String getDescription() {
        return this.description;
    }

    public final List<PhotosPhotoSizes> getSizes() {
        return this.sizes;
    }

    public final Integer getThumbId() {
        return this.thumbId;
    }

    public final BaseBoolInt getThumbIsLast() {
        return this.thumbIsLast;
    }

    public final String getThumbSrc() {
        return this.thumbSrc;
    }

    public final BaseBoolInt getUploadByAdminsOnly() {
        return this.uploadByAdminsOnly;
    }
}
