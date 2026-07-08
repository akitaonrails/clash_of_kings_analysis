package com.vk.sdk.api.audio.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseImage;
import com.vk.sdk.api.groups.dto.GroupsGroupFull;
import com.vk.sdk.api.users.dto.UsersUserMin;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AudioArtist.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000F\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b$\b\u0086\b\u0018\u00002\u00020\u0001BÁ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t\u0012\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\t\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0007\u0012\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\t\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\u0013\u0018\u00010\t\u0012\u0010\b\u0002\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0015\u0018\u00010\t\u0012\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0017\u0018\u00010\t¢\u0006\u0002\u0010\u0018J\t\u0010(\u001a\u00020\u0003HÆ\u0003J\u000b\u0010)\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010*\u001a\n\u0012\u0004\u0012\u00020\u0013\u0018\u00010\tHÆ\u0003J\u0011\u0010+\u001a\n\u0012\u0004\u0012\u00020\u0015\u0018\u00010\tHÆ\u0003J\u0011\u0010,\u001a\n\u0012\u0004\u0012\u00020\u0017\u0018\u00010\tHÆ\u0003J\u000b\u0010-\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010.\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010/\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0011\u00100\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0003J\u0011\u00101\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\tHÆ\u0003J\u0010\u00102\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00103\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0011\u00104\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\tHÆ\u0003JÌ\u0001\u00105\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t2\u0010\b\u0002\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\t2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\t2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\u0013\u0018\u00010\t2\u0010\b\u0002\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0015\u0018\u00010\t2\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0017\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u00106J\u0013\u00107\u001a\u00020\u00072\b\u00108\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00109\u001a\u00020\u0013HÖ\u0001J\t\u0010:\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u001aR\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u001b\u0010\u001cR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001aR\u001e\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u001e\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0017\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010 R\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010\u001aR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u0006\u0010\u001cR\u001a\u0010\r\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\r\u0010\u001cR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010\u001aR\u001e\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\u0013\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010 R\u001e\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010 R\u001e\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010 R\u001e\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0015\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010 ¨\u0006;"}, d2 = {"Lcom/vk/sdk/api/audio/dto/AudioArtist;", "", "name", "", "domain", "id", "isAlbumCover", "", "photo", "", "Lcom/vk/sdk/api/base/dto/BaseImage;", "photos", "Lcom/vk/sdk/api/audio/dto/AudioPhotosByType;", "isFollowed", "canFollow", "genres", "Lcom/vk/sdk/api/audio/dto/AudioGenre;", "bio", "pages", "", "profiles", "Lcom/vk/sdk/api/users/dto/UsersUserMin;", "groups", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFull;", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/String;Ljava/util/List;Ljava/util/List;Ljava/util/List;)V", "getBio", "()Ljava/lang/String;", "getCanFollow", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getDomain", "getGenres", "()Ljava/util/List;", "getGroups", "getId", "getName", "getPages", "getPhoto", "getPhotos", "getProfiles", "component1", "component10", "component11", "component12", "component13", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/String;Ljava/util/List;Ljava/util/List;Ljava/util/List;)Lcom/vk/sdk/api/audio/dto/AudioArtist;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AudioArtist {

    @SerializedName("bio")
    private final String bio;

    @SerializedName("can_follow")
    private final Boolean canFollow;

    @SerializedName("domain")
    private final String domain;

    @SerializedName("genres")
    private final List<AudioGenre> genres;

    @SerializedName("groups")
    private final List<GroupsGroupFull> groups;

    @SerializedName("id")
    private final String id;

    @SerializedName("is_album_cover")
    private final Boolean isAlbumCover;

    @SerializedName("is_followed")
    private final Boolean isFollowed;

    @SerializedName("name")
    private final String name;

    @SerializedName("pages")
    private final List<Integer> pages;

    @SerializedName("photo")
    private final List<BaseImage> photo;

    @SerializedName("photos")
    private final List<AudioPhotosByType> photos;

    @SerializedName("profiles")
    private final List<UsersUserMin> profiles;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getName() {
        return this.name;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getBio() {
        return this.bio;
    }

    public final List<Integer> component11() {
        return this.pages;
    }

    public final List<UsersUserMin> component12() {
        return this.profiles;
    }

    public final List<GroupsGroupFull> component13() {
        return this.groups;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getDomain() {
        return this.domain;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Boolean getIsAlbumCover() {
        return this.isAlbumCover;
    }

    public final List<BaseImage> component5() {
        return this.photo;
    }

    public final List<AudioPhotosByType> component6() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getIsFollowed() {
        return this.isFollowed;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Boolean getCanFollow() {
        return this.canFollow;
    }

    public final List<AudioGenre> component9() {
        return this.genres;
    }

    public final AudioArtist copy(String name, String domain, String id, Boolean isAlbumCover, List<BaseImage> photo, List<AudioPhotosByType> photos, Boolean isFollowed, Boolean canFollow, List<AudioGenre> genres, String bio, List<Integer> pages, List<UsersUserMin> profiles, List<GroupsGroupFull> groups) {
        Intrinsics.checkNotNullParameter(name, "name");
        return new AudioArtist(name, domain, id, isAlbumCover, photo, photos, isFollowed, canFollow, genres, bio, pages, profiles, groups);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AudioArtist)) {
            return false;
        }
        AudioArtist audioArtist = (AudioArtist) other;
        return Intrinsics.areEqual(this.name, audioArtist.name) && Intrinsics.areEqual(this.domain, audioArtist.domain) && Intrinsics.areEqual(this.id, audioArtist.id) && Intrinsics.areEqual(this.isAlbumCover, audioArtist.isAlbumCover) && Intrinsics.areEqual(this.photo, audioArtist.photo) && Intrinsics.areEqual(this.photos, audioArtist.photos) && Intrinsics.areEqual(this.isFollowed, audioArtist.isFollowed) && Intrinsics.areEqual(this.canFollow, audioArtist.canFollow) && Intrinsics.areEqual(this.genres, audioArtist.genres) && Intrinsics.areEqual(this.bio, audioArtist.bio) && Intrinsics.areEqual(this.pages, audioArtist.pages) && Intrinsics.areEqual(this.profiles, audioArtist.profiles) && Intrinsics.areEqual(this.groups, audioArtist.groups);
    }

    public int hashCode() {
        int iHashCode = this.name.hashCode() * 31;
        String str = this.domain;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.id;
        int iHashCode3 = (iHashCode2 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Boolean bool = this.isAlbumCover;
        int iHashCode4 = (iHashCode3 + (bool == null ? 0 : bool.hashCode())) * 31;
        List<BaseImage> list = this.photo;
        int iHashCode5 = (iHashCode4 + (list == null ? 0 : list.hashCode())) * 31;
        List<AudioPhotosByType> list2 = this.photos;
        int iHashCode6 = (iHashCode5 + (list2 == null ? 0 : list2.hashCode())) * 31;
        Boolean bool2 = this.isFollowed;
        int iHashCode7 = (iHashCode6 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.canFollow;
        int iHashCode8 = (iHashCode7 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        List<AudioGenre> list3 = this.genres;
        int iHashCode9 = (iHashCode8 + (list3 == null ? 0 : list3.hashCode())) * 31;
        String str3 = this.bio;
        int iHashCode10 = (iHashCode9 + (str3 == null ? 0 : str3.hashCode())) * 31;
        List<Integer> list4 = this.pages;
        int iHashCode11 = (iHashCode10 + (list4 == null ? 0 : list4.hashCode())) * 31;
        List<UsersUserMin> list5 = this.profiles;
        int iHashCode12 = (iHashCode11 + (list5 == null ? 0 : list5.hashCode())) * 31;
        List<GroupsGroupFull> list6 = this.groups;
        return iHashCode12 + (list6 != null ? list6.hashCode() : 0);
    }

    public String toString() {
        return "AudioArtist(name=" + this.name + ", domain=" + this.domain + ", id=" + this.id + ", isAlbumCover=" + this.isAlbumCover + ", photo=" + this.photo + ", photos=" + this.photos + ", isFollowed=" + this.isFollowed + ", canFollow=" + this.canFollow + ", genres=" + this.genres + ", bio=" + this.bio + ", pages=" + this.pages + ", profiles=" + this.profiles + ", groups=" + this.groups + ')';
    }

    public AudioArtist(String name, String str, String str2, Boolean bool, List<BaseImage> list, List<AudioPhotosByType> list2, Boolean bool2, Boolean bool3, List<AudioGenre> list3, String str3, List<Integer> list4, List<UsersUserMin> list5, List<GroupsGroupFull> list6) {
        Intrinsics.checkNotNullParameter(name, "name");
        this.name = name;
        this.domain = str;
        this.id = str2;
        this.isAlbumCover = bool;
        this.photo = list;
        this.photos = list2;
        this.isFollowed = bool2;
        this.canFollow = bool3;
        this.genres = list3;
        this.bio = str3;
        this.pages = list4;
        this.profiles = list5;
        this.groups = list6;
    }

    public /* synthetic */ AudioArtist(String str, String str2, String str3, Boolean bool, List list, List list2, Boolean bool2, Boolean bool3, List list3, String str4, List list4, List list5, List list6, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, (i & 2) != 0 ? null : str2, (i & 4) != 0 ? null : str3, (i & 8) != 0 ? null : bool, (i & 16) != 0 ? null : list, (i & 32) != 0 ? null : list2, (i & 64) != 0 ? null : bool2, (i & 128) != 0 ? null : bool3, (i & 256) != 0 ? null : list3, (i & 512) != 0 ? null : str4, (i & 1024) != 0 ? null : list4, (i & 2048) != 0 ? null : list5, (i & 4096) == 0 ? list6 : null);
    }

    public final String getName() {
        return this.name;
    }

    public final String getDomain() {
        return this.domain;
    }

    public final String getId() {
        return this.id;
    }

    public final Boolean isAlbumCover() {
        return this.isAlbumCover;
    }

    public final List<BaseImage> getPhoto() {
        return this.photo;
    }

    public final List<AudioPhotosByType> getPhotos() {
        return this.photos;
    }

    public final Boolean isFollowed() {
        return this.isFollowed;
    }

    public final Boolean getCanFollow() {
        return this.canFollow;
    }

    public final List<AudioGenre> getGenres() {
        return this.genres;
    }

    public final String getBio() {
        return this.bio;
    }

    public final List<Integer> getPages() {
        return this.pages;
    }

    public final List<UsersUserMin> getProfiles() {
        return this.profiles;
    }

    public final List<GroupsGroupFull> getGroups() {
        return this.groups;
    }
}
