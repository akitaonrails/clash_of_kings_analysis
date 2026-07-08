package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsCountersGroup.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b2\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B¹\u0001\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010$\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010%\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010&\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010'\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010(\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010)\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010*\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010+\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010,\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010-\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010.\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u0010/\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u00100\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u00101\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014J\u0010\u00102\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014JÂ\u0001\u00103\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u00104J\u0013\u00105\u001a\u0002062\b\u00107\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00108\u001a\u00020\u0003HÖ\u0001J\t\u00109\u001a\u00020:HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0013\u0010\u0014R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0016\u0010\u0014R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0017\u0010\u0014R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0018\u0010\u0014R\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0019\u0010\u0014R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001a\u0010\u0014R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001b\u0010\u0014R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001c\u0010\u0014R\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001d\u0010\u0014R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001e\u0010\u0014R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u001f\u0010\u0014R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b \u0010\u0014R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b!\u0010\u0014R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\"\u0010\u0014R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b#\u0010\u0014¨\u0006;"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsCountersGroup;", "", "addresses", "", "albums", "audios", "audioPlaylists", "docs", "market", "photos", "topics", "videos", "marketServices", "podcasts", "articles", "narratives", "clips", "clipsFollowers", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getAddresses", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAlbums", "getArticles", "getAudioPlaylists", "getAudios", "getClips", "getClipsFollowers", "getDocs", "getMarket", "getMarketServices", "getNarratives", "getPhotos", "getPodcasts", "getTopics", "getVideos", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/groups/dto/GroupsCountersGroup;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsCountersGroup {

    @SerializedName("addresses")
    private final Integer addresses;

    @SerializedName("albums")
    private final Integer albums;

    @SerializedName("articles")
    private final Integer articles;

    @SerializedName("audio_playlists")
    private final Integer audioPlaylists;

    @SerializedName("audios")
    private final Integer audios;

    @SerializedName("clips")
    private final Integer clips;

    @SerializedName("clips_followers")
    private final Integer clipsFollowers;

    @SerializedName("docs")
    private final Integer docs;

    @SerializedName("market")
    private final Integer market;

    @SerializedName("market_services")
    private final Integer marketServices;

    @SerializedName("narratives")
    private final Integer narratives;

    @SerializedName("photos")
    private final Integer photos;

    @SerializedName("podcasts")
    private final Integer podcasts;

    @SerializedName("topics")
    private final Integer topics;

    @SerializedName("videos")
    private final Integer videos;

    public GroupsCountersGroup() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 32767, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getAddresses() {
        return this.addresses;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getMarketServices() {
        return this.marketServices;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getPodcasts() {
        return this.podcasts;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getArticles() {
        return this.articles;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Integer getNarratives() {
        return this.narratives;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getClips() {
        return this.clips;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getClipsFollowers() {
        return this.clipsFollowers;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getAlbums() {
        return this.albums;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getAudios() {
        return this.audios;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getAudioPlaylists() {
        return this.audioPlaylists;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getDocs() {
        return this.docs;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getMarket() {
        return this.market;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getPhotos() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getTopics() {
        return this.topics;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getVideos() {
        return this.videos;
    }

    public final GroupsCountersGroup copy(Integer addresses, Integer albums, Integer audios, Integer audioPlaylists, Integer docs, Integer market, Integer photos, Integer topics, Integer videos, Integer marketServices, Integer podcasts, Integer articles, Integer narratives, Integer clips, Integer clipsFollowers) {
        return new GroupsCountersGroup(addresses, albums, audios, audioPlaylists, docs, market, photos, topics, videos, marketServices, podcasts, articles, narratives, clips, clipsFollowers);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsCountersGroup)) {
            return false;
        }
        GroupsCountersGroup groupsCountersGroup = (GroupsCountersGroup) other;
        return Intrinsics.areEqual(this.addresses, groupsCountersGroup.addresses) && Intrinsics.areEqual(this.albums, groupsCountersGroup.albums) && Intrinsics.areEqual(this.audios, groupsCountersGroup.audios) && Intrinsics.areEqual(this.audioPlaylists, groupsCountersGroup.audioPlaylists) && Intrinsics.areEqual(this.docs, groupsCountersGroup.docs) && Intrinsics.areEqual(this.market, groupsCountersGroup.market) && Intrinsics.areEqual(this.photos, groupsCountersGroup.photos) && Intrinsics.areEqual(this.topics, groupsCountersGroup.topics) && Intrinsics.areEqual(this.videos, groupsCountersGroup.videos) && Intrinsics.areEqual(this.marketServices, groupsCountersGroup.marketServices) && Intrinsics.areEqual(this.podcasts, groupsCountersGroup.podcasts) && Intrinsics.areEqual(this.articles, groupsCountersGroup.articles) && Intrinsics.areEqual(this.narratives, groupsCountersGroup.narratives) && Intrinsics.areEqual(this.clips, groupsCountersGroup.clips) && Intrinsics.areEqual(this.clipsFollowers, groupsCountersGroup.clipsFollowers);
    }

    public int hashCode() {
        Integer num = this.addresses;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.albums;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.audios;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.audioPlaylists;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Integer num5 = this.docs;
        int iHashCode5 = (iHashCode4 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.market;
        int iHashCode6 = (iHashCode5 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.photos;
        int iHashCode7 = (iHashCode6 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.topics;
        int iHashCode8 = (iHashCode7 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.videos;
        int iHashCode9 = (iHashCode8 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.marketServices;
        int iHashCode10 = (iHashCode9 + (num10 == null ? 0 : num10.hashCode())) * 31;
        Integer num11 = this.podcasts;
        int iHashCode11 = (iHashCode10 + (num11 == null ? 0 : num11.hashCode())) * 31;
        Integer num12 = this.articles;
        int iHashCode12 = (iHashCode11 + (num12 == null ? 0 : num12.hashCode())) * 31;
        Integer num13 = this.narratives;
        int iHashCode13 = (iHashCode12 + (num13 == null ? 0 : num13.hashCode())) * 31;
        Integer num14 = this.clips;
        int iHashCode14 = (iHashCode13 + (num14 == null ? 0 : num14.hashCode())) * 31;
        Integer num15 = this.clipsFollowers;
        return iHashCode14 + (num15 != null ? num15.hashCode() : 0);
    }

    public String toString() {
        return "GroupsCountersGroup(addresses=" + this.addresses + ", albums=" + this.albums + ", audios=" + this.audios + ", audioPlaylists=" + this.audioPlaylists + ", docs=" + this.docs + ", market=" + this.market + ", photos=" + this.photos + ", topics=" + this.topics + ", videos=" + this.videos + ", marketServices=" + this.marketServices + ", podcasts=" + this.podcasts + ", articles=" + this.articles + ", narratives=" + this.narratives + ", clips=" + this.clips + ", clipsFollowers=" + this.clipsFollowers + ')';
    }

    public GroupsCountersGroup(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, Integer num14, Integer num15) {
        this.addresses = num;
        this.albums = num2;
        this.audios = num3;
        this.audioPlaylists = num4;
        this.docs = num5;
        this.market = num6;
        this.photos = num7;
        this.topics = num8;
        this.videos = num9;
        this.marketServices = num10;
        this.podcasts = num11;
        this.articles = num12;
        this.narratives = num13;
        this.clips = num14;
        this.clipsFollowers = num15;
    }

    public /* synthetic */ GroupsCountersGroup(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, Integer num14, Integer num15, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : num5, (i & 32) != 0 ? null : num6, (i & 64) != 0 ? null : num7, (i & 128) != 0 ? null : num8, (i & 256) != 0 ? null : num9, (i & 512) != 0 ? null : num10, (i & 1024) != 0 ? null : num11, (i & 2048) != 0 ? null : num12, (i & 4096) != 0 ? null : num13, (i & 8192) != 0 ? null : num14, (i & 16384) == 0 ? num15 : null);
    }

    public final Integer getAddresses() {
        return this.addresses;
    }

    public final Integer getAlbums() {
        return this.albums;
    }

    public final Integer getAudios() {
        return this.audios;
    }

    public final Integer getAudioPlaylists() {
        return this.audioPlaylists;
    }

    public final Integer getDocs() {
        return this.docs;
    }

    public final Integer getMarket() {
        return this.market;
    }

    public final Integer getPhotos() {
        return this.photos;
    }

    public final Integer getTopics() {
        return this.topics;
    }

    public final Integer getVideos() {
        return this.videos;
    }

    public final Integer getMarketServices() {
        return this.marketServices;
    }

    public final Integer getPodcasts() {
        return this.podcasts;
    }

    public final Integer getArticles() {
        return this.articles;
    }

    public final Integer getNarratives() {
        return this.narratives;
    }

    public final Integer getClips() {
        return this.clips;
    }

    public final Integer getClipsFollowers() {
        return this.clipsFollowers;
    }
}
