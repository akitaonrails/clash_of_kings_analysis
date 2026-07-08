package com.vk.sdk.api.stats.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StatsSexAge.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0014\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B=\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\tJ\t\u0010\u0012\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0013\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJH\u0010\u0017\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0018J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u0005HÖ\u0001J\t\u0010\u001d\u001a\u00020\u0003HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\r\u0010\u000bR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u000e\u0010\u000bR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u000f\u0010\u000bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/stats/dto/StatsSexAge;", "", "value", "", "count", "", "reach", "reachSubscribers", "countSubscribers", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCountSubscribers", "getReach", "getReachSubscribers", "getValue", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/stats/dto/StatsSexAge;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StatsSexAge {

    @SerializedName("count")
    private final Integer count;

    @SerializedName("count_subscribers")
    private final Integer countSubscribers;

    @SerializedName("reach")
    private final Integer reach;

    @SerializedName("reach_subscribers")
    private final Integer reachSubscribers;

    @SerializedName("value")
    private final String value;

    public static /* synthetic */ StatsSexAge copy$default(StatsSexAge statsSexAge, String str, Integer num, Integer num2, Integer num3, Integer num4, int i, Object obj) {
        if ((i & 1) != 0) {
            str = statsSexAge.value;
        }
        if ((i & 2) != 0) {
            num = statsSexAge.count;
        }
        Integer num5 = num;
        if ((i & 4) != 0) {
            num2 = statsSexAge.reach;
        }
        Integer num6 = num2;
        if ((i & 8) != 0) {
            num3 = statsSexAge.reachSubscribers;
        }
        Integer num7 = num3;
        if ((i & 16) != 0) {
            num4 = statsSexAge.countSubscribers;
        }
        return statsSexAge.copy(str, num5, num6, num7, num4);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getValue() {
        return this.value;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getReach() {
        return this.reach;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getReachSubscribers() {
        return this.reachSubscribers;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getCountSubscribers() {
        return this.countSubscribers;
    }

    public final StatsSexAge copy(String value, Integer count, Integer reach, Integer reachSubscribers, Integer countSubscribers) {
        Intrinsics.checkNotNullParameter(value, "value");
        return new StatsSexAge(value, count, reach, reachSubscribers, countSubscribers);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StatsSexAge)) {
            return false;
        }
        StatsSexAge statsSexAge = (StatsSexAge) other;
        return Intrinsics.areEqual(this.value, statsSexAge.value) && Intrinsics.areEqual(this.count, statsSexAge.count) && Intrinsics.areEqual(this.reach, statsSexAge.reach) && Intrinsics.areEqual(this.reachSubscribers, statsSexAge.reachSubscribers) && Intrinsics.areEqual(this.countSubscribers, statsSexAge.countSubscribers);
    }

    public int hashCode() {
        int iHashCode = this.value.hashCode() * 31;
        Integer num = this.count;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.reach;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.reachSubscribers;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.countSubscribers;
        return iHashCode4 + (num4 != null ? num4.hashCode() : 0);
    }

    public String toString() {
        return "StatsSexAge(value=" + this.value + ", count=" + this.count + ", reach=" + this.reach + ", reachSubscribers=" + this.reachSubscribers + ", countSubscribers=" + this.countSubscribers + ')';
    }

    public StatsSexAge(String value, Integer num, Integer num2, Integer num3, Integer num4) {
        Intrinsics.checkNotNullParameter(value, "value");
        this.value = value;
        this.count = num;
        this.reach = num2;
        this.reachSubscribers = num3;
        this.countSubscribers = num4;
    }

    public /* synthetic */ StatsSexAge(String str, Integer num, Integer num2, Integer num3, Integer num4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : num2, (i & 8) != 0 ? null : num3, (i & 16) != 0 ? null : num4);
    }

    public final String getValue() {
        return this.value;
    }

    public final Integer getCount() {
        return this.count;
    }

    public final Integer getReach() {
        return this.reach;
    }

    public final Integer getReachSubscribers() {
        return this.reachSubscribers;
    }

    public final Integer getCountSubscribers() {
        return this.countSubscribers;
    }
}
