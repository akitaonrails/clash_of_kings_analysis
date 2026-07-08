package com.vk.sdk.api.users.dto;

import com.facebook.internal.NativeProtocol;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersUserCounters.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\bJ\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0099\u0002\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u001aJ\u0010\u00104\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00105\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00106\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00107\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00108\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00109\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010:\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010;\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010<\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010=\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010>\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010?\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010@\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010A\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010B\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010C\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010D\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010E\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010F\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010G\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010H\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010I\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u0010J\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001cJ¢\u0002\u0010K\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010LJ\u0013\u0010M\u001a\u00020N2\b\u0010O\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010P\u001a\u00020\u0003HÖ\u0001J\t\u0010Q\u001a\u00020RHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u001b\u0010\u001cR\u001a\u0010\u0015\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u001e\u0010\u001cR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u001f\u0010\u001cR\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b \u0010\u001cR\u001a\u0010\u0019\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b!\u0010\u001cR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\"\u0010\u001cR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b#\u0010\u001cR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b$\u0010\u001cR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b%\u0010\u001cR\u001a\u0010\u0013\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b&\u0010\u001cR\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b'\u0010\u001cR\u001a\u0010\u0012\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b(\u0010\u001cR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b)\u0010\u001cR\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b*\u0010\u001cR\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b+\u0010\u001cR\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b,\u0010\u001cR\u001a\u0010\u0017\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b-\u0010\u001cR\u001a\u0010\u0014\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b.\u0010\u001cR\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b/\u0010\u001cR\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b0\u0010\u001cR\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b1\u0010\u001cR\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b2\u0010\u001cR\u001a\u0010\u0016\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b3\u0010\u001c¨\u0006S"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersUserCounters;", "", "albums", "", "audios", "followers", NativeProtocol.AUDIENCE_FRIENDS, "gifts", "groups", "notes", "onlineFriends", "pages", "photos", "subscriptions", "userPhotos", "userVideos", "videos", "newPhotoTags", "newRecognitionTags", "mutualFriends", "posts", "articles", "wishes", "podcasts", "clips", "clipsFollowers", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getAlbums", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getArticles", "getAudios", "getClips", "getClipsFollowers", "getFollowers", "getFriends", "getGifts", "getGroups", "getMutualFriends", "getNewPhotoTags", "getNewRecognitionTags", "getNotes", "getOnlineFriends", "getPages", "getPhotos", "getPodcasts", "getPosts", "getSubscriptions", "getUserPhotos", "getUserVideos", "getVideos", "getWishes", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/users/dto/UsersUserCounters;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersUserCounters {

    @SerializedName("albums")
    private final Integer albums;

    @SerializedName("articles")
    private final Integer articles;

    @SerializedName("audios")
    private final Integer audios;

    @SerializedName("clips")
    private final Integer clips;

    @SerializedName("clips_followers")
    private final Integer clipsFollowers;

    @SerializedName("followers")
    private final Integer followers;

    @SerializedName(NativeProtocol.AUDIENCE_FRIENDS)
    private final Integer friends;

    @SerializedName("gifts")
    private final Integer gifts;

    @SerializedName("groups")
    private final Integer groups;

    @SerializedName("mutual_friends")
    private final Integer mutualFriends;

    @SerializedName("new_photo_tags")
    private final Integer newPhotoTags;

    @SerializedName("new_recognition_tags")
    private final Integer newRecognitionTags;

    @SerializedName("notes")
    private final Integer notes;

    @SerializedName("online_friends")
    private final Integer onlineFriends;

    @SerializedName("pages")
    private final Integer pages;

    @SerializedName("photos")
    private final Integer photos;

    @SerializedName("podcasts")
    private final Integer podcasts;

    @SerializedName("posts")
    private final Integer posts;

    @SerializedName("subscriptions")
    private final Integer subscriptions;

    @SerializedName("user_photos")
    private final Integer userPhotos;

    @SerializedName("user_videos")
    private final Integer userVideos;

    @SerializedName("videos")
    private final Integer videos;

    @SerializedName("wishes")
    private final Integer wishes;

    public UsersUserCounters() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 8388607, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getAlbums() {
        return this.albums;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getPhotos() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getSubscriptions() {
        return this.subscriptions;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getUserPhotos() {
        return this.userPhotos;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Integer getUserVideos() {
        return this.userVideos;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getVideos() {
        return this.videos;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getNewPhotoTags() {
        return this.newPhotoTags;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Integer getNewRecognitionTags() {
        return this.newRecognitionTags;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final Integer getMutualFriends() {
        return this.mutualFriends;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getPosts() {
        return this.posts;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final Integer getArticles() {
        return this.articles;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getAudios() {
        return this.audios;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Integer getWishes() {
        return this.wishes;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final Integer getPodcasts() {
        return this.podcasts;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final Integer getClips() {
        return this.clips;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final Integer getClipsFollowers() {
        return this.clipsFollowers;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getFollowers() {
        return this.followers;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getFriends() {
        return this.friends;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getGifts() {
        return this.gifts;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getGroups() {
        return this.groups;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getNotes() {
        return this.notes;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getOnlineFriends() {
        return this.onlineFriends;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getPages() {
        return this.pages;
    }

    public final UsersUserCounters copy(Integer albums, Integer audios, Integer followers, Integer friends, Integer gifts, Integer groups, Integer notes, Integer onlineFriends, Integer pages, Integer photos, Integer subscriptions, Integer userPhotos, Integer userVideos, Integer videos, Integer newPhotoTags, Integer newRecognitionTags, Integer mutualFriends, Integer posts, Integer articles, Integer wishes, Integer podcasts, Integer clips, Integer clipsFollowers) {
        return new UsersUserCounters(albums, audios, followers, friends, gifts, groups, notes, onlineFriends, pages, photos, subscriptions, userPhotos, userVideos, videos, newPhotoTags, newRecognitionTags, mutualFriends, posts, articles, wishes, podcasts, clips, clipsFollowers);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersUserCounters)) {
            return false;
        }
        UsersUserCounters usersUserCounters = (UsersUserCounters) other;
        return Intrinsics.areEqual(this.albums, usersUserCounters.albums) && Intrinsics.areEqual(this.audios, usersUserCounters.audios) && Intrinsics.areEqual(this.followers, usersUserCounters.followers) && Intrinsics.areEqual(this.friends, usersUserCounters.friends) && Intrinsics.areEqual(this.gifts, usersUserCounters.gifts) && Intrinsics.areEqual(this.groups, usersUserCounters.groups) && Intrinsics.areEqual(this.notes, usersUserCounters.notes) && Intrinsics.areEqual(this.onlineFriends, usersUserCounters.onlineFriends) && Intrinsics.areEqual(this.pages, usersUserCounters.pages) && Intrinsics.areEqual(this.photos, usersUserCounters.photos) && Intrinsics.areEqual(this.subscriptions, usersUserCounters.subscriptions) && Intrinsics.areEqual(this.userPhotos, usersUserCounters.userPhotos) && Intrinsics.areEqual(this.userVideos, usersUserCounters.userVideos) && Intrinsics.areEqual(this.videos, usersUserCounters.videos) && Intrinsics.areEqual(this.newPhotoTags, usersUserCounters.newPhotoTags) && Intrinsics.areEqual(this.newRecognitionTags, usersUserCounters.newRecognitionTags) && Intrinsics.areEqual(this.mutualFriends, usersUserCounters.mutualFriends) && Intrinsics.areEqual(this.posts, usersUserCounters.posts) && Intrinsics.areEqual(this.articles, usersUserCounters.articles) && Intrinsics.areEqual(this.wishes, usersUserCounters.wishes) && Intrinsics.areEqual(this.podcasts, usersUserCounters.podcasts) && Intrinsics.areEqual(this.clips, usersUserCounters.clips) && Intrinsics.areEqual(this.clipsFollowers, usersUserCounters.clipsFollowers);
    }

    public int hashCode() {
        Integer num = this.albums;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.audios;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.followers;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.friends;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Integer num5 = this.gifts;
        int iHashCode5 = (iHashCode4 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.groups;
        int iHashCode6 = (iHashCode5 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.notes;
        int iHashCode7 = (iHashCode6 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.onlineFriends;
        int iHashCode8 = (iHashCode7 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.pages;
        int iHashCode9 = (iHashCode8 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.photos;
        int iHashCode10 = (iHashCode9 + (num10 == null ? 0 : num10.hashCode())) * 31;
        Integer num11 = this.subscriptions;
        int iHashCode11 = (iHashCode10 + (num11 == null ? 0 : num11.hashCode())) * 31;
        Integer num12 = this.userPhotos;
        int iHashCode12 = (iHashCode11 + (num12 == null ? 0 : num12.hashCode())) * 31;
        Integer num13 = this.userVideos;
        int iHashCode13 = (iHashCode12 + (num13 == null ? 0 : num13.hashCode())) * 31;
        Integer num14 = this.videos;
        int iHashCode14 = (iHashCode13 + (num14 == null ? 0 : num14.hashCode())) * 31;
        Integer num15 = this.newPhotoTags;
        int iHashCode15 = (iHashCode14 + (num15 == null ? 0 : num15.hashCode())) * 31;
        Integer num16 = this.newRecognitionTags;
        int iHashCode16 = (iHashCode15 + (num16 == null ? 0 : num16.hashCode())) * 31;
        Integer num17 = this.mutualFriends;
        int iHashCode17 = (iHashCode16 + (num17 == null ? 0 : num17.hashCode())) * 31;
        Integer num18 = this.posts;
        int iHashCode18 = (iHashCode17 + (num18 == null ? 0 : num18.hashCode())) * 31;
        Integer num19 = this.articles;
        int iHashCode19 = (iHashCode18 + (num19 == null ? 0 : num19.hashCode())) * 31;
        Integer num20 = this.wishes;
        int iHashCode20 = (iHashCode19 + (num20 == null ? 0 : num20.hashCode())) * 31;
        Integer num21 = this.podcasts;
        int iHashCode21 = (iHashCode20 + (num21 == null ? 0 : num21.hashCode())) * 31;
        Integer num22 = this.clips;
        int iHashCode22 = (iHashCode21 + (num22 == null ? 0 : num22.hashCode())) * 31;
        Integer num23 = this.clipsFollowers;
        return iHashCode22 + (num23 != null ? num23.hashCode() : 0);
    }

    public String toString() {
        return "UsersUserCounters(albums=" + this.albums + ", audios=" + this.audios + ", followers=" + this.followers + ", friends=" + this.friends + ", gifts=" + this.gifts + ", groups=" + this.groups + ", notes=" + this.notes + ", onlineFriends=" + this.onlineFriends + ", pages=" + this.pages + ", photos=" + this.photos + ", subscriptions=" + this.subscriptions + ", userPhotos=" + this.userPhotos + ", userVideos=" + this.userVideos + ", videos=" + this.videos + ", newPhotoTags=" + this.newPhotoTags + ", newRecognitionTags=" + this.newRecognitionTags + ", mutualFriends=" + this.mutualFriends + ", posts=" + this.posts + ", articles=" + this.articles + ", wishes=" + this.wishes + ", podcasts=" + this.podcasts + ", clips=" + this.clips + ", clipsFollowers=" + this.clipsFollowers + ')';
    }

    public UsersUserCounters(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, Integer num14, Integer num15, Integer num16, Integer num17, Integer num18, Integer num19, Integer num20, Integer num21, Integer num22, Integer num23) {
        this.albums = num;
        this.audios = num2;
        this.followers = num3;
        this.friends = num4;
        this.gifts = num5;
        this.groups = num6;
        this.notes = num7;
        this.onlineFriends = num8;
        this.pages = num9;
        this.photos = num10;
        this.subscriptions = num11;
        this.userPhotos = num12;
        this.userVideos = num13;
        this.videos = num14;
        this.newPhotoTags = num15;
        this.newRecognitionTags = num16;
        this.mutualFriends = num17;
        this.posts = num18;
        this.articles = num19;
        this.wishes = num20;
        this.podcasts = num21;
        this.clips = num22;
        this.clipsFollowers = num23;
    }

    public /* synthetic */ UsersUserCounters(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, Integer num14, Integer num15, Integer num16, Integer num17, Integer num18, Integer num19, Integer num20, Integer num21, Integer num22, Integer num23, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : num5, (i & 32) != 0 ? null : num6, (i & 64) != 0 ? null : num7, (i & 128) != 0 ? null : num8, (i & 256) != 0 ? null : num9, (i & 512) != 0 ? null : num10, (i & 1024) != 0 ? null : num11, (i & 2048) != 0 ? null : num12, (i & 4096) != 0 ? null : num13, (i & 8192) != 0 ? null : num14, (i & 16384) != 0 ? null : num15, (i & 32768) != 0 ? null : num16, (i & 65536) != 0 ? null : num17, (i & 131072) != 0 ? null : num18, (i & 262144) != 0 ? null : num19, (i & 524288) != 0 ? null : num20, (i & 1048576) != 0 ? null : num21, (i & 2097152) != 0 ? null : num22, (i & 4194304) != 0 ? null : num23);
    }

    public final Integer getAlbums() {
        return this.albums;
    }

    public final Integer getAudios() {
        return this.audios;
    }

    public final Integer getFollowers() {
        return this.followers;
    }

    public final Integer getFriends() {
        return this.friends;
    }

    public final Integer getGifts() {
        return this.gifts;
    }

    public final Integer getGroups() {
        return this.groups;
    }

    public final Integer getNotes() {
        return this.notes;
    }

    public final Integer getOnlineFriends() {
        return this.onlineFriends;
    }

    public final Integer getPages() {
        return this.pages;
    }

    public final Integer getPhotos() {
        return this.photos;
    }

    public final Integer getSubscriptions() {
        return this.subscriptions;
    }

    public final Integer getUserPhotos() {
        return this.userPhotos;
    }

    public final Integer getUserVideos() {
        return this.userVideos;
    }

    public final Integer getVideos() {
        return this.videos;
    }

    public final Integer getNewPhotoTags() {
        return this.newPhotoTags;
    }

    public final Integer getNewRecognitionTags() {
        return this.newRecognitionTags;
    }

    public final Integer getMutualFriends() {
        return this.mutualFriends;
    }

    public final Integer getPosts() {
        return this.posts;
    }

    public final Integer getArticles() {
        return this.articles;
    }

    public final Integer getWishes() {
        return this.wishes;
    }

    public final Integer getPodcasts() {
        return this.podcasts;
    }

    public final Integer getClips() {
        return this.clips;
    }

    public final Integer getClipsFollowers() {
        return this.clipsFollowers;
    }
}
