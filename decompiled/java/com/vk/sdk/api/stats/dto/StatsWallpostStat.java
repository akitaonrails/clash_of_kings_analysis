package com.vk.sdk.api.stats.dto;

import com.facebook.share.internal.MessengerShareContentUtility;
import com.facebook.share.internal.ShareConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StatsWallpostStat.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\r\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b#\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B³\u0001\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u0011¢\u0006\u0002\u0010\u0013J\u0010\u0010%\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010&\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010'\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010(\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010)\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0011\u0010*\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u0011HÆ\u0003J\u0010\u0010+\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010,\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010-\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010.\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u0010/\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u00100\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u00101\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J\u0010\u00102\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0015J¼\u0001\u00103\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u0011HÆ\u0001¢\u0006\u0002\u00104J\u0013\u00105\u001a\u0002062\b\u00107\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00108\u001a\u00020\u0003HÖ\u0001J\t\u00109\u001a\u00020:HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u0014\u0010\u0015R\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u0017\u0010\u0015R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u0018\u0010\u0015R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u0019\u0010\u0015R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001a\u0010\u0015R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001b\u0010\u0015R\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001c\u0010\u0015R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001d\u0010\u0015R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001e\u0010\u0015R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b\u001f\u0010\u0015R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b \u0010\u0015R\u001e\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\"R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b#\u0010\u0015R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0016\u001a\u0004\b$\u0010\u0015¨\u0006;"}, d2 = {"Lcom/vk/sdk/api/stats/dto/StatsWallpostStat;", "", ShareConstants.RESULT_POST_ID, "", MessengerShareContentUtility.SHARE_BUTTON_HIDE, "joinGroup", "links", "reachSubscribers", "reachSubscribersCount", "reachTotal", "reachTotalCount", "reachViral", "reachAds", "report", "toGroup", "unsubscribe", "sexAge", "", "Lcom/vk/sdk/api/stats/dto/StatsSexAge;", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)V", "getHide", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getJoinGroup", "getLinks", "getPostId", "getReachAds", "getReachSubscribers", "getReachSubscribersCount", "getReachTotal", "getReachTotalCount", "getReachViral", "getReport", "getSexAge", "()Ljava/util/List;", "getToGroup", "getUnsubscribe", "component1", "component10", "component11", "component12", "component13", "component14", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/sdk/api/stats/dto/StatsWallpostStat;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StatsWallpostStat {

    @SerializedName(MessengerShareContentUtility.SHARE_BUTTON_HIDE)
    private final Integer hide;

    @SerializedName(FirebaseAnalytics.Event.JOIN_GROUP)
    private final Integer joinGroup;

    @SerializedName("links")
    private final Integer links;

    @SerializedName(ShareConstants.WEB_DIALOG_RESULT_PARAM_POST_ID)
    private final Integer postId;

    @SerializedName("reach_ads")
    private final Integer reachAds;

    @SerializedName("reach_subscribers")
    private final Integer reachSubscribers;

    @SerializedName("reach_subscribers_count")
    private final Integer reachSubscribersCount;

    @SerializedName("reach_total")
    private final Integer reachTotal;

    @SerializedName("reach_total_count")
    private final Integer reachTotalCount;

    @SerializedName("reach_viral")
    private final Integer reachViral;

    @SerializedName("report")
    private final Integer report;

    @SerializedName("sex_age")
    private final List<StatsSexAge> sexAge;

    @SerializedName("to_group")
    private final Integer toGroup;

    @SerializedName("unsubscribe")
    private final Integer unsubscribe;

    public StatsWallpostStat() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, 16383, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getPostId() {
        return this.postId;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getReachAds() {
        return this.reachAds;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getReport() {
        return this.report;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getToGroup() {
        return this.toGroup;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Integer getUnsubscribe() {
        return this.unsubscribe;
    }

    public final List<StatsSexAge> component14() {
        return this.sexAge;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getHide() {
        return this.hide;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getJoinGroup() {
        return this.joinGroup;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getLinks() {
        return this.links;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getReachSubscribers() {
        return this.reachSubscribers;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getReachSubscribersCount() {
        return this.reachSubscribersCount;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getReachTotal() {
        return this.reachTotal;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getReachTotalCount() {
        return this.reachTotalCount;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getReachViral() {
        return this.reachViral;
    }

    public final StatsWallpostStat copy(Integer postId, Integer hide, Integer joinGroup, Integer links, Integer reachSubscribers, Integer reachSubscribersCount, Integer reachTotal, Integer reachTotalCount, Integer reachViral, Integer reachAds, Integer report, Integer toGroup, Integer unsubscribe, List<StatsSexAge> sexAge) {
        return new StatsWallpostStat(postId, hide, joinGroup, links, reachSubscribers, reachSubscribersCount, reachTotal, reachTotalCount, reachViral, reachAds, report, toGroup, unsubscribe, sexAge);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StatsWallpostStat)) {
            return false;
        }
        StatsWallpostStat statsWallpostStat = (StatsWallpostStat) other;
        return Intrinsics.areEqual(this.postId, statsWallpostStat.postId) && Intrinsics.areEqual(this.hide, statsWallpostStat.hide) && Intrinsics.areEqual(this.joinGroup, statsWallpostStat.joinGroup) && Intrinsics.areEqual(this.links, statsWallpostStat.links) && Intrinsics.areEqual(this.reachSubscribers, statsWallpostStat.reachSubscribers) && Intrinsics.areEqual(this.reachSubscribersCount, statsWallpostStat.reachSubscribersCount) && Intrinsics.areEqual(this.reachTotal, statsWallpostStat.reachTotal) && Intrinsics.areEqual(this.reachTotalCount, statsWallpostStat.reachTotalCount) && Intrinsics.areEqual(this.reachViral, statsWallpostStat.reachViral) && Intrinsics.areEqual(this.reachAds, statsWallpostStat.reachAds) && Intrinsics.areEqual(this.report, statsWallpostStat.report) && Intrinsics.areEqual(this.toGroup, statsWallpostStat.toGroup) && Intrinsics.areEqual(this.unsubscribe, statsWallpostStat.unsubscribe) && Intrinsics.areEqual(this.sexAge, statsWallpostStat.sexAge);
    }

    public int hashCode() {
        Integer num = this.postId;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.hide;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.joinGroup;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.links;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Integer num5 = this.reachSubscribers;
        int iHashCode5 = (iHashCode4 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.reachSubscribersCount;
        int iHashCode6 = (iHashCode5 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.reachTotal;
        int iHashCode7 = (iHashCode6 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.reachTotalCount;
        int iHashCode8 = (iHashCode7 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.reachViral;
        int iHashCode9 = (iHashCode8 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.reachAds;
        int iHashCode10 = (iHashCode9 + (num10 == null ? 0 : num10.hashCode())) * 31;
        Integer num11 = this.report;
        int iHashCode11 = (iHashCode10 + (num11 == null ? 0 : num11.hashCode())) * 31;
        Integer num12 = this.toGroup;
        int iHashCode12 = (iHashCode11 + (num12 == null ? 0 : num12.hashCode())) * 31;
        Integer num13 = this.unsubscribe;
        int iHashCode13 = (iHashCode12 + (num13 == null ? 0 : num13.hashCode())) * 31;
        List<StatsSexAge> list = this.sexAge;
        return iHashCode13 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "StatsWallpostStat(postId=" + this.postId + ", hide=" + this.hide + ", joinGroup=" + this.joinGroup + ", links=" + this.links + ", reachSubscribers=" + this.reachSubscribers + ", reachSubscribersCount=" + this.reachSubscribersCount + ", reachTotal=" + this.reachTotal + ", reachTotalCount=" + this.reachTotalCount + ", reachViral=" + this.reachViral + ", reachAds=" + this.reachAds + ", report=" + this.report + ", toGroup=" + this.toGroup + ", unsubscribe=" + this.unsubscribe + ", sexAge=" + this.sexAge + ')';
    }

    public StatsWallpostStat(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, List<StatsSexAge> list) {
        this.postId = num;
        this.hide = num2;
        this.joinGroup = num3;
        this.links = num4;
        this.reachSubscribers = num5;
        this.reachSubscribersCount = num6;
        this.reachTotal = num7;
        this.reachTotalCount = num8;
        this.reachViral = num9;
        this.reachAds = num10;
        this.report = num11;
        this.toGroup = num12;
        this.unsubscribe = num13;
        this.sexAge = list;
    }

    public /* synthetic */ StatsWallpostStat(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, Integer num7, Integer num8, Integer num9, Integer num10, Integer num11, Integer num12, Integer num13, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : num5, (i & 32) != 0 ? null : num6, (i & 64) != 0 ? null : num7, (i & 128) != 0 ? null : num8, (i & 256) != 0 ? null : num9, (i & 512) != 0 ? null : num10, (i & 1024) != 0 ? null : num11, (i & 2048) != 0 ? null : num12, (i & 4096) != 0 ? null : num13, (i & 8192) == 0 ? list : null);
    }

    public final Integer getPostId() {
        return this.postId;
    }

    public final Integer getHide() {
        return this.hide;
    }

    public final Integer getJoinGroup() {
        return this.joinGroup;
    }

    public final Integer getLinks() {
        return this.links;
    }

    public final Integer getReachSubscribers() {
        return this.reachSubscribers;
    }

    public final Integer getReachSubscribersCount() {
        return this.reachSubscribersCount;
    }

    public final Integer getReachTotal() {
        return this.reachTotal;
    }

    public final Integer getReachTotalCount() {
        return this.reachTotalCount;
    }

    public final Integer getReachViral() {
        return this.reachViral;
    }

    public final Integer getReachAds() {
        return this.reachAds;
    }

    public final Integer getReport() {
        return this.report;
    }

    public final Integer getToGroup() {
        return this.toGroup;
    }

    public final Integer getUnsubscribe() {
        return this.unsubscribe;
    }

    public final List<StatsSexAge> getSexAge() {
        return this.sexAge;
    }
}
