package com.vk.sdk.api.utils.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UtilsStatsExtended.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BS\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\n¢\u0006\u0002\u0010\fJ\u0011\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0018\u001a\u0004\u0018\u00010\nHÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010\u0019\u001a\u0004\u0018\u00010\nHÆ\u0003¢\u0006\u0002\u0010\u0012J\\\u0010\u001a\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00032\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\nHÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\nHÖ\u0001J\t\u0010 \u001a\u00020!HÖ\u0001R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u001e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000eR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000eR\u001a\u0010\t\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0011\u0010\u0012R\u001a\u0010\u000b\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0014\u0010\u0012¨\u0006\""}, d2 = {"Lcom/vk/sdk/api/utils/dto/UtilsStatsExtended;", "", "cities", "", "Lcom/vk/sdk/api/utils/dto/UtilsStatsCity;", "countries", "Lcom/vk/sdk/api/utils/dto/UtilsStatsCountry;", "sexAge", "Lcom/vk/sdk/api/utils/dto/UtilsStatsSexAge;", "timestamp", "", "views", "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCities", "()Ljava/util/List;", "getCountries", "getSexAge", "getTimestamp", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getViews", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/utils/dto/UtilsStatsExtended;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UtilsStatsExtended {

    @SerializedName("cities")
    private final List<UtilsStatsCity> cities;

    @SerializedName("countries")
    private final List<UtilsStatsCountry> countries;

    @SerializedName("sex_age")
    private final List<UtilsStatsSexAge> sexAge;

    @SerializedName("timestamp")
    private final Integer timestamp;

    @SerializedName("views")
    private final Integer views;

    public UtilsStatsExtended() {
        this(null, null, null, null, null, 31, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ UtilsStatsExtended copy$default(UtilsStatsExtended utilsStatsExtended, List list, List list2, List list3, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = utilsStatsExtended.cities;
        }
        if ((i & 2) != 0) {
            list2 = utilsStatsExtended.countries;
        }
        List list4 = list2;
        if ((i & 4) != 0) {
            list3 = utilsStatsExtended.sexAge;
        }
        List list5 = list3;
        if ((i & 8) != 0) {
            num = utilsStatsExtended.timestamp;
        }
        Integer num3 = num;
        if ((i & 16) != 0) {
            num2 = utilsStatsExtended.views;
        }
        return utilsStatsExtended.copy(list, list4, list5, num3, num2);
    }

    public final List<UtilsStatsCity> component1() {
        return this.cities;
    }

    public final List<UtilsStatsCountry> component2() {
        return this.countries;
    }

    public final List<UtilsStatsSexAge> component3() {
        return this.sexAge;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getTimestamp() {
        return this.timestamp;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getViews() {
        return this.views;
    }

    public final UtilsStatsExtended copy(List<UtilsStatsCity> cities, List<UtilsStatsCountry> countries, List<UtilsStatsSexAge> sexAge, Integer timestamp, Integer views) {
        return new UtilsStatsExtended(cities, countries, sexAge, timestamp, views);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UtilsStatsExtended)) {
            return false;
        }
        UtilsStatsExtended utilsStatsExtended = (UtilsStatsExtended) other;
        return Intrinsics.areEqual(this.cities, utilsStatsExtended.cities) && Intrinsics.areEqual(this.countries, utilsStatsExtended.countries) && Intrinsics.areEqual(this.sexAge, utilsStatsExtended.sexAge) && Intrinsics.areEqual(this.timestamp, utilsStatsExtended.timestamp) && Intrinsics.areEqual(this.views, utilsStatsExtended.views);
    }

    public int hashCode() {
        List<UtilsStatsCity> list = this.cities;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        List<UtilsStatsCountry> list2 = this.countries;
        int iHashCode2 = (iHashCode + (list2 == null ? 0 : list2.hashCode())) * 31;
        List<UtilsStatsSexAge> list3 = this.sexAge;
        int iHashCode3 = (iHashCode2 + (list3 == null ? 0 : list3.hashCode())) * 31;
        Integer num = this.timestamp;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.views;
        return iHashCode4 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "UtilsStatsExtended(cities=" + this.cities + ", countries=" + this.countries + ", sexAge=" + this.sexAge + ", timestamp=" + this.timestamp + ", views=" + this.views + ')';
    }

    public UtilsStatsExtended(List<UtilsStatsCity> list, List<UtilsStatsCountry> list2, List<UtilsStatsSexAge> list3, Integer num, Integer num2) {
        this.cities = list;
        this.countries = list2;
        this.sexAge = list3;
        this.timestamp = num;
        this.views = num2;
    }

    public /* synthetic */ UtilsStatsExtended(List list, List list2, List list3, Integer num, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : list2, (i & 4) != 0 ? null : list3, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : num2);
    }

    public final List<UtilsStatsCity> getCities() {
        return this.cities;
    }

    public final List<UtilsStatsCountry> getCountries() {
        return this.countries;
    }

    public final List<UtilsStatsSexAge> getSexAge() {
        return this.sexAge;
    }

    public final Integer getTimestamp() {
        return this.timestamp;
    }

    public final Integer getViews() {
        return this.views;
    }
}
