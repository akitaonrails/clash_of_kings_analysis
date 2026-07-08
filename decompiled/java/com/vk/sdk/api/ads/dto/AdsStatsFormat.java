package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsStatsFormat.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b+\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B¡\u0001\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0011J\u0010\u0010\"\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010#\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010$\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010%\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010&\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010'\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u000b\u0010(\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010)\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010*\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u000b\u0010+\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010,\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010-\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013J\u0010\u0010.\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0013Jª\u0001\u0010/\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u00100J\u0013\u00101\u001a\u0002022\b\u00103\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00104\u001a\u00020\u0003HÖ\u0001J\t\u00105\u001a\u00020\u0006HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u0012\u0010\u0013R\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u0017\u0010\u0013R\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u0018\u0010\u0013R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u0019\u0010\u0013R\u0018\u0010\t\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u0016R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u001b\u0010\u0013R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u001c\u0010\u0013R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u001d\u0010\u0013R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u001e\u0010\u0013R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u001f\u0010\u0013R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b \u0010\u0013R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b!\u0010\u0013¨\u00066"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsStatsFormat;", "", "clicks", "", "linkExternalClicks", "day", "", "impressions", "joinRate", "month", "overall", "reach", "spent", "videoClicksSite", "videoViews", "videoViewsFull", "videoViewsHalf", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getClicks", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDay", "()Ljava/lang/String;", "getImpressions", "getJoinRate", "getLinkExternalClicks", "getMonth", "getOverall", "getReach", "getSpent", "getVideoClicksSite", "getVideoViews", "getVideoViewsFull", "getVideoViewsHalf", "component1", "component10", "component11", "component12", "component13", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/ads/dto/AdsStatsFormat;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsStatsFormat {

    @SerializedName("clicks")
    private final Integer clicks;

    @SerializedName("day")
    private final String day;

    @SerializedName("impressions")
    private final Integer impressions;

    @SerializedName("join_rate")
    private final Integer joinRate;

    @SerializedName("link_external_clicks")
    private final Integer linkExternalClicks;

    @SerializedName("month")
    private final String month;

    @SerializedName("overall")
    private final Integer overall;

    @SerializedName("reach")
    private final Integer reach;

    @SerializedName("spent")
    private final Integer spent;

    @SerializedName("video_clicks_site")
    private final Integer videoClicksSite;

    @SerializedName("video_views")
    private final Integer videoViews;

    @SerializedName("video_views_full")
    private final Integer videoViewsFull;

    @SerializedName("video_views_half")
    private final Integer videoViewsHalf;

    public AdsStatsFormat() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, 8191, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getClicks() {
        return this.clicks;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getVideoClicksSite() {
        return this.videoClicksSite;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getVideoViews() {
        return this.videoViews;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getVideoViewsFull() {
        return this.videoViewsFull;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Integer getVideoViewsHalf() {
        return this.videoViewsHalf;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getLinkExternalClicks() {
        return this.linkExternalClicks;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDay() {
        return this.day;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getImpressions() {
        return this.impressions;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getJoinRate() {
        return this.joinRate;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getMonth() {
        return this.month;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getOverall() {
        return this.overall;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getReach() {
        return this.reach;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getSpent() {
        return this.spent;
    }

    public final AdsStatsFormat copy(Integer clicks, Integer linkExternalClicks, String day, Integer impressions, Integer joinRate, String month, Integer overall, Integer reach, Integer spent, Integer videoClicksSite, Integer videoViews, Integer videoViewsFull, Integer videoViewsHalf) {
        return new AdsStatsFormat(clicks, linkExternalClicks, day, impressions, joinRate, month, overall, reach, spent, videoClicksSite, videoViews, videoViewsFull, videoViewsHalf);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsStatsFormat)) {
            return false;
        }
        AdsStatsFormat adsStatsFormat = (AdsStatsFormat) other;
        return Intrinsics.areEqual(this.clicks, adsStatsFormat.clicks) && Intrinsics.areEqual(this.linkExternalClicks, adsStatsFormat.linkExternalClicks) && Intrinsics.areEqual(this.day, adsStatsFormat.day) && Intrinsics.areEqual(this.impressions, adsStatsFormat.impressions) && Intrinsics.areEqual(this.joinRate, adsStatsFormat.joinRate) && Intrinsics.areEqual(this.month, adsStatsFormat.month) && Intrinsics.areEqual(this.overall, adsStatsFormat.overall) && Intrinsics.areEqual(this.reach, adsStatsFormat.reach) && Intrinsics.areEqual(this.spent, adsStatsFormat.spent) && Intrinsics.areEqual(this.videoClicksSite, adsStatsFormat.videoClicksSite) && Intrinsics.areEqual(this.videoViews, adsStatsFormat.videoViews) && Intrinsics.areEqual(this.videoViewsFull, adsStatsFormat.videoViewsFull) && Intrinsics.areEqual(this.videoViewsHalf, adsStatsFormat.videoViewsHalf);
    }

    public int hashCode() {
        Integer num = this.clicks;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.linkExternalClicks;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        String str = this.day;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num3 = this.impressions;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.joinRate;
        int iHashCode5 = (iHashCode4 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str2 = this.month;
        int iHashCode6 = (iHashCode5 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num5 = this.overall;
        int iHashCode7 = (iHashCode6 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.reach;
        int iHashCode8 = (iHashCode7 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.spent;
        int iHashCode9 = (iHashCode8 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.videoClicksSite;
        int iHashCode10 = (iHashCode9 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.videoViews;
        int iHashCode11 = (iHashCode10 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.videoViewsFull;
        int iHashCode12 = (iHashCode11 + (num10 == null ? 0 : num10.hashCode())) * 31;
        Integer num11 = this.videoViewsHalf;
        return iHashCode12 + (num11 != null ? num11.hashCode() : 0);
    }

    public String toString() {
        return "AdsStatsFormat(clicks=" + this.clicks + ", linkExternalClicks=" + this.linkExternalClicks + ", day=" + this.day + ", impressions=" + this.impressions + ", joinRate=" + this.joinRate + ", month=" + this.month + ", overall=" + this.overall + ", reach=" + this.reach + ", spent=" + this.spent + ", videoClicksSite=" + this.videoClicksSite + ", videoViews=" + this.videoViews + ", videoViewsFull=" + this.videoViewsFull + ", videoViewsHalf=" + this.videoViewsHalf + ')';
    }

    public AdsStatsFormat(Integer num, Integer num2, String str, Integer num3, Integer num4, String str2, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11) {
        this.clicks = num;
        this.linkExternalClicks = num2;
        this.day = str;
        this.impressions = num3;
        this.joinRate = num4;
        this.month = str2;
        this.overall = num5;
        this.reach = num6;
        this.spent = num7;
        this.videoClicksSite = num8;
        this.videoViews = num9;
        this.videoViewsFull = num10;
        this.videoViewsHalf = num11;
    }

    public /* synthetic */ AdsStatsFormat(Integer num, Integer num2, String str, Integer num3, Integer num4, String str2, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : num3, (i & 16) != 0 ? null : num4, (i & 32) != 0 ? null : str2, (i & 64) != 0 ? null : num5, (i & 128) != 0 ? null : num6, (i & 256) != 0 ? null : num7, (i & 512) != 0 ? null : num8, (i & 1024) != 0 ? null : num9, (i & 2048) != 0 ? null : num10, (i & 4096) == 0 ? num11 : null);
    }

    public final Integer getClicks() {
        return this.clicks;
    }

    public final Integer getLinkExternalClicks() {
        return this.linkExternalClicks;
    }

    public final String getDay() {
        return this.day;
    }

    public final Integer getImpressions() {
        return this.impressions;
    }

    public final Integer getJoinRate() {
        return this.joinRate;
    }

    public final String getMonth() {
        return this.month;
    }

    public final Integer getOverall() {
        return this.overall;
    }

    public final Integer getReach() {
        return this.reach;
    }

    public final Integer getSpent() {
        return this.spent;
    }

    public final Integer getVideoClicksSite() {
        return this.videoClicksSite;
    }

    public final Integer getVideoViews() {
        return this.videoViews;
    }

    public final Integer getVideoViewsFull() {
        return this.videoViewsFull;
    }

    public final Integer getVideoViewsHalf() {
        return this.videoViewsHalf;
    }
}
