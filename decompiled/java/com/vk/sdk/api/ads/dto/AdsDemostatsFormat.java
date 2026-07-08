package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsDemostatsFormat.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000>\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0016\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001Bq\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\u0010\b\u0002\u0010\f\u001a\n\u0012\u0004\u0012\u00020\r\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u000e\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u0003¢\u0006\u0002\u0010\u0010J\u0011\u0010\u001c\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u001d\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u001e\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010\u001f\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010 \u001a\u0004\u0018\u00010\u000bHÆ\u0003¢\u0006\u0002\u0010\u0018J\u0011\u0010!\u001a\n\u0012\u0004\u0012\u00020\r\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\"\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u0003HÆ\u0003Jz\u0010#\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\u0010\b\u0002\u0010\f\u001a\n\u0012\u0004\u0012\u00020\r\u0018\u00010\u00032\u0010\b\u0002\u0010\u000e\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010$J\u0013\u0010%\u001a\u00020&2\b\u0010'\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010(\u001a\u00020\u000bHÖ\u0001J\t\u0010)\u001a\u00020\bHÖ\u0001R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u001e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0012R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u0018\u0010\t\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0015R\u001a\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u0017\u0010\u0018R\u001e\u0010\f\u001a\n\u0012\u0004\u0012\u00020\r\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u0012R\u001e\u0010\u000e\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u0012¨\u0006*"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsDemostatsFormat;", "", "age", "", "Lcom/vk/sdk/api/ads/dto/AdsStatsAge;", "cities", "Lcom/vk/sdk/api/ads/dto/AdsStatsCities;", "day", "", "month", "overall", "", "sex", "Lcom/vk/sdk/api/ads/dto/AdsStatsSex;", "sexAge", "Lcom/vk/sdk/api/ads/dto/AdsStatsSexAge;", "(Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/util/List;)V", "getAge", "()Ljava/util/List;", "getCities", "getDay", "()Ljava/lang/String;", "getMonth", "getOverall", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getSex", "getSexAge", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "(Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/util/List;)Lcom/vk/sdk/api/ads/dto/AdsDemostatsFormat;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsDemostatsFormat {

    @SerializedName("age")
    private final List<AdsStatsAge> age;

    @SerializedName("cities")
    private final List<AdsStatsCities> cities;

    @SerializedName("day")
    private final String day;

    @SerializedName("month")
    private final String month;

    @SerializedName("overall")
    private final Integer overall;

    @SerializedName("sex")
    private final List<AdsStatsSex> sex;

    @SerializedName("sex_age")
    private final List<AdsStatsSexAge> sexAge;

    public AdsDemostatsFormat() {
        this(null, null, null, null, null, null, null, 127, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ AdsDemostatsFormat copy$default(AdsDemostatsFormat adsDemostatsFormat, List list, List list2, String str, String str2, Integer num, List list3, List list4, int i, Object obj) {
        if ((i & 1) != 0) {
            list = adsDemostatsFormat.age;
        }
        if ((i & 2) != 0) {
            list2 = adsDemostatsFormat.cities;
        }
        List list5 = list2;
        if ((i & 4) != 0) {
            str = adsDemostatsFormat.day;
        }
        String str3 = str;
        if ((i & 8) != 0) {
            str2 = adsDemostatsFormat.month;
        }
        String str4 = str2;
        if ((i & 16) != 0) {
            num = adsDemostatsFormat.overall;
        }
        Integer num2 = num;
        if ((i & 32) != 0) {
            list3 = adsDemostatsFormat.sex;
        }
        List list6 = list3;
        if ((i & 64) != 0) {
            list4 = adsDemostatsFormat.sexAge;
        }
        return adsDemostatsFormat.copy(list, list5, str3, str4, num2, list6, list4);
    }

    public final List<AdsStatsAge> component1() {
        return this.age;
    }

    public final List<AdsStatsCities> component2() {
        return this.cities;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDay() {
        return this.day;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getMonth() {
        return this.month;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getOverall() {
        return this.overall;
    }

    public final List<AdsStatsSex> component6() {
        return this.sex;
    }

    public final List<AdsStatsSexAge> component7() {
        return this.sexAge;
    }

    public final AdsDemostatsFormat copy(List<AdsStatsAge> age, List<AdsStatsCities> cities, String day, String month, Integer overall, List<AdsStatsSex> sex, List<AdsStatsSexAge> sexAge) {
        return new AdsDemostatsFormat(age, cities, day, month, overall, sex, sexAge);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsDemostatsFormat)) {
            return false;
        }
        AdsDemostatsFormat adsDemostatsFormat = (AdsDemostatsFormat) other;
        return Intrinsics.areEqual(this.age, adsDemostatsFormat.age) && Intrinsics.areEqual(this.cities, adsDemostatsFormat.cities) && Intrinsics.areEqual(this.day, adsDemostatsFormat.day) && Intrinsics.areEqual(this.month, adsDemostatsFormat.month) && Intrinsics.areEqual(this.overall, adsDemostatsFormat.overall) && Intrinsics.areEqual(this.sex, adsDemostatsFormat.sex) && Intrinsics.areEqual(this.sexAge, adsDemostatsFormat.sexAge);
    }

    public int hashCode() {
        List<AdsStatsAge> list = this.age;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        List<AdsStatsCities> list2 = this.cities;
        int iHashCode2 = (iHashCode + (list2 == null ? 0 : list2.hashCode())) * 31;
        String str = this.day;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.month;
        int iHashCode4 = (iHashCode3 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num = this.overall;
        int iHashCode5 = (iHashCode4 + (num == null ? 0 : num.hashCode())) * 31;
        List<AdsStatsSex> list3 = this.sex;
        int iHashCode6 = (iHashCode5 + (list3 == null ? 0 : list3.hashCode())) * 31;
        List<AdsStatsSexAge> list4 = this.sexAge;
        return iHashCode6 + (list4 != null ? list4.hashCode() : 0);
    }

    public String toString() {
        return "AdsDemostatsFormat(age=" + this.age + ", cities=" + this.cities + ", day=" + this.day + ", month=" + this.month + ", overall=" + this.overall + ", sex=" + this.sex + ", sexAge=" + this.sexAge + ')';
    }

    public AdsDemostatsFormat(List<AdsStatsAge> list, List<AdsStatsCities> list2, String str, String str2, Integer num, List<AdsStatsSex> list3, List<AdsStatsSexAge> list4) {
        this.age = list;
        this.cities = list2;
        this.day = str;
        this.month = str2;
        this.overall = num;
        this.sex = list3;
        this.sexAge = list4;
    }

    public /* synthetic */ AdsDemostatsFormat(List list, List list2, String str, String str2, Integer num, List list3, List list4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : list2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : str2, (i & 16) != 0 ? null : num, (i & 32) != 0 ? null : list3, (i & 64) != 0 ? null : list4);
    }

    public final List<AdsStatsAge> getAge() {
        return this.age;
    }

    public final List<AdsStatsCities> getCities() {
        return this.cities;
    }

    public final String getDay() {
        return this.day;
    }

    public final String getMonth() {
        return this.month;
    }

    public final Integer getOverall() {
        return this.overall;
    }

    public final List<AdsStatsSex> getSex() {
        return this.sex;
    }

    public final List<AdsStatsSexAge> getSexAge() {
        return this.sexAge;
    }
}
