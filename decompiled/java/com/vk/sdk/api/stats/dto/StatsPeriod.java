package com.vk.sdk.api.stats.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StatsPeriod.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0013\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0001¢\u0006\u0002\u0010\bJ\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u000b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0001HÆ\u0003JE\u0010\u0015\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0001HÆ\u0001J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u001aHÖ\u0001J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\fR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\fR\u0018\u0010\u0007\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\f¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/stats/dto/StatsPeriod;", "", "activity", "Lcom/vk/sdk/api/stats/dto/StatsActivity;", "periodFrom", "periodTo", "reach", "visitors", "(Lcom/vk/sdk/api/stats/dto/StatsActivity;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V", "getActivity", "()Lcom/vk/sdk/api/stats/dto/StatsActivity;", "getPeriodFrom", "()Ljava/lang/Object;", "getPeriodTo", "getReach", "getVisitors", "component1", "component2", "component3", "component4", "component5", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StatsPeriod {

    @SerializedName("activity")
    private final StatsActivity activity;

    @SerializedName("period_from")
    private final Object periodFrom;

    @SerializedName("period_to")
    private final Object periodTo;

    @SerializedName("reach")
    private final Object reach;

    @SerializedName("visitors")
    private final Object visitors;

    public StatsPeriod() {
        this(null, null, null, null, null, 31, null);
    }

    public static /* synthetic */ StatsPeriod copy$default(StatsPeriod statsPeriod, StatsActivity statsActivity, Object obj, Object obj2, Object obj3, Object obj4, int i, Object obj5) {
        if ((i & 1) != 0) {
            statsActivity = statsPeriod.activity;
        }
        if ((i & 2) != 0) {
            obj = statsPeriod.periodFrom;
        }
        Object obj6 = obj;
        if ((i & 4) != 0) {
            obj2 = statsPeriod.periodTo;
        }
        Object obj7 = obj2;
        if ((i & 8) != 0) {
            obj3 = statsPeriod.reach;
        }
        Object obj8 = obj3;
        if ((i & 16) != 0) {
            obj4 = statsPeriod.visitors;
        }
        return statsPeriod.copy(statsActivity, obj6, obj7, obj8, obj4);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final StatsActivity getActivity() {
        return this.activity;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Object getPeriodFrom() {
        return this.periodFrom;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Object getPeriodTo() {
        return this.periodTo;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Object getReach() {
        return this.reach;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Object getVisitors() {
        return this.visitors;
    }

    public final StatsPeriod copy(StatsActivity activity, Object periodFrom, Object periodTo, Object reach, Object visitors) {
        return new StatsPeriod(activity, periodFrom, periodTo, reach, visitors);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StatsPeriod)) {
            return false;
        }
        StatsPeriod statsPeriod = (StatsPeriod) other;
        return Intrinsics.areEqual(this.activity, statsPeriod.activity) && Intrinsics.areEqual(this.periodFrom, statsPeriod.periodFrom) && Intrinsics.areEqual(this.periodTo, statsPeriod.periodTo) && Intrinsics.areEqual(this.reach, statsPeriod.reach) && Intrinsics.areEqual(this.visitors, statsPeriod.visitors);
    }

    public int hashCode() {
        StatsActivity statsActivity = this.activity;
        int iHashCode = (statsActivity == null ? 0 : statsActivity.hashCode()) * 31;
        Object obj = this.periodFrom;
        int iHashCode2 = (iHashCode + (obj == null ? 0 : obj.hashCode())) * 31;
        Object obj2 = this.periodTo;
        int iHashCode3 = (iHashCode2 + (obj2 == null ? 0 : obj2.hashCode())) * 31;
        Object obj3 = this.reach;
        int iHashCode4 = (iHashCode3 + (obj3 == null ? 0 : obj3.hashCode())) * 31;
        Object obj4 = this.visitors;
        return iHashCode4 + (obj4 != null ? obj4.hashCode() : 0);
    }

    public String toString() {
        return "StatsPeriod(activity=" + this.activity + ", periodFrom=" + this.periodFrom + ", periodTo=" + this.periodTo + ", reach=" + this.reach + ", visitors=" + this.visitors + ')';
    }

    public StatsPeriod(StatsActivity statsActivity, Object obj, Object obj2, Object obj3, Object obj4) {
        this.activity = statsActivity;
        this.periodFrom = obj;
        this.periodTo = obj2;
        this.reach = obj3;
        this.visitors = obj4;
    }

    public /* synthetic */ StatsPeriod(StatsActivity statsActivity, Object obj, Object obj2, Object obj3, Object obj4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : statsActivity, (i & 2) != 0 ? null : obj, (i & 4) != 0 ? null : obj2, (i & 8) != 0 ? null : obj3, (i & 16) != 0 ? null : obj4);
    }

    public final StatsActivity getActivity() {
        return this.activity;
    }

    public final Object getPeriodFrom() {
        return this.periodFrom;
    }

    public final Object getPeriodTo() {
        return this.periodTo;
    }

    public final Object getReach() {
        return this.reach;
    }

    public final Object getVisitors() {
        return this.visitors;
    }
}
