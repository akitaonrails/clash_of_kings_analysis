package com.vk.sdk.api.photos.dto;

import com.facebook.share.internal.MessengerShareContentUtility;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosTagsSuggestionItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000:\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0015\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001Be\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n\u0012\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0007\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000eJ\u000b\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u001b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u001c\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001d\u001a\u0004\u0018\u00010\nHÆ\u0003J\u0011\u0010\u001e\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001f\u001a\u0004\u0018\u00010\u0003HÆ\u0003Ji\u0010 \u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n2\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u00072\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010!\u001a\u00020\"2\b\u0010#\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010$\u001a\u00020%HÖ\u0001J\t\u0010&\u001a\u00020\u0003HÖ\u0001R\u001e\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0018\u0010\t\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014R\u001e\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0010R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0012R\u0018\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0012R\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0012¨\u0006'"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItem;", "", "title", "", "caption", "type", MessengerShareContentUtility.BUTTONS, "", "Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton;", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "tags", "Lcom/vk/sdk/api/photos/dto/PhotosPhotoTag;", "trackCode", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Ljava/util/List;Ljava/lang/String;)V", "getButtons", "()Ljava/util/List;", "getCaption", "()Ljava/lang/String;", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getTags", "getTitle", "getTrackCode", "getType", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosTagsSuggestionItem {

    @SerializedName(MessengerShareContentUtility.BUTTONS)
    private final List<PhotosTagsSuggestionItemButton> buttons;

    @SerializedName("caption")
    private final String caption;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("tags")
    private final List<PhotosPhotoTag> tags;

    @SerializedName("title")
    private final String title;

    @SerializedName("track_code")
    private final String trackCode;

    @SerializedName("type")
    private final String type;

    public PhotosTagsSuggestionItem() {
        this(null, null, null, null, null, null, null, 127, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ PhotosTagsSuggestionItem copy$default(PhotosTagsSuggestionItem photosTagsSuggestionItem, String str, String str2, String str3, List list, PhotosPhoto photosPhoto, List list2, String str4, int i, Object obj) {
        if ((i & 1) != 0) {
            str = photosTagsSuggestionItem.title;
        }
        if ((i & 2) != 0) {
            str2 = photosTagsSuggestionItem.caption;
        }
        String str5 = str2;
        if ((i & 4) != 0) {
            str3 = photosTagsSuggestionItem.type;
        }
        String str6 = str3;
        if ((i & 8) != 0) {
            list = photosTagsSuggestionItem.buttons;
        }
        List list3 = list;
        if ((i & 16) != 0) {
            photosPhoto = photosTagsSuggestionItem.photo;
        }
        PhotosPhoto photosPhoto2 = photosPhoto;
        if ((i & 32) != 0) {
            list2 = photosTagsSuggestionItem.tags;
        }
        List list4 = list2;
        if ((i & 64) != 0) {
            str4 = photosTagsSuggestionItem.trackCode;
        }
        return photosTagsSuggestionItem.copy(str, str5, str6, list3, photosPhoto2, list4, str4);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getCaption() {
        return this.caption;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getType() {
        return this.type;
    }

    public final List<PhotosTagsSuggestionItemButton> component4() {
        return this.buttons;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final List<PhotosPhotoTag> component6() {
        return this.tags;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getTrackCode() {
        return this.trackCode;
    }

    public final PhotosTagsSuggestionItem copy(String title, String caption, String type, List<PhotosTagsSuggestionItemButton> buttons, PhotosPhoto photo, List<PhotosPhotoTag> tags, String trackCode) {
        return new PhotosTagsSuggestionItem(title, caption, type, buttons, photo, tags, trackCode);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosTagsSuggestionItem)) {
            return false;
        }
        PhotosTagsSuggestionItem photosTagsSuggestionItem = (PhotosTagsSuggestionItem) other;
        return Intrinsics.areEqual(this.title, photosTagsSuggestionItem.title) && Intrinsics.areEqual(this.caption, photosTagsSuggestionItem.caption) && Intrinsics.areEqual(this.type, photosTagsSuggestionItem.type) && Intrinsics.areEqual(this.buttons, photosTagsSuggestionItem.buttons) && Intrinsics.areEqual(this.photo, photosTagsSuggestionItem.photo) && Intrinsics.areEqual(this.tags, photosTagsSuggestionItem.tags) && Intrinsics.areEqual(this.trackCode, photosTagsSuggestionItem.trackCode);
    }

    public int hashCode() {
        String str = this.title;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        String str2 = this.caption;
        int iHashCode2 = (iHashCode + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.type;
        int iHashCode3 = (iHashCode2 + (str3 == null ? 0 : str3.hashCode())) * 31;
        List<PhotosTagsSuggestionItemButton> list = this.buttons;
        int iHashCode4 = (iHashCode3 + (list == null ? 0 : list.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode5 = (iHashCode4 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        List<PhotosPhotoTag> list2 = this.tags;
        int iHashCode6 = (iHashCode5 + (list2 == null ? 0 : list2.hashCode())) * 31;
        String str4 = this.trackCode;
        return iHashCode6 + (str4 != null ? str4.hashCode() : 0);
    }

    public String toString() {
        return "PhotosTagsSuggestionItem(title=" + this.title + ", caption=" + this.caption + ", type=" + this.type + ", buttons=" + this.buttons + ", photo=" + this.photo + ", tags=" + this.tags + ", trackCode=" + this.trackCode + ')';
    }

    public PhotosTagsSuggestionItem(String str, String str2, String str3, List<PhotosTagsSuggestionItemButton> list, PhotosPhoto photosPhoto, List<PhotosPhotoTag> list2, String str4) {
        this.title = str;
        this.caption = str2;
        this.type = str3;
        this.buttons = list;
        this.photo = photosPhoto;
        this.tags = list2;
        this.trackCode = str4;
    }

    public /* synthetic */ PhotosTagsSuggestionItem(String str, String str2, String str3, List list, PhotosPhoto photosPhoto, List list2, String str4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : str2, (i & 4) != 0 ? null : str3, (i & 8) != 0 ? null : list, (i & 16) != 0 ? null : photosPhoto, (i & 32) != 0 ? null : list2, (i & 64) != 0 ? null : str4);
    }

    public final String getTitle() {
        return this.title;
    }

    public final String getCaption() {
        return this.caption;
    }

    public final String getType() {
        return this.type;
    }

    public final List<PhotosTagsSuggestionItemButton> getButtons() {
        return this.buttons;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final List<PhotosPhotoTag> getTags() {
        return this.tags;
    }

    public final String getTrackCode() {
        return this.trackCode;
    }
}
