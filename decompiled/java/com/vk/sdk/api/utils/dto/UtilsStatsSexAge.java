package com.vk.sdk.api.utils.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UtilsStatsSexAge.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u000b\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u000f\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000bJ2\u0010\u0011\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0012J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0005HÖ\u0001J\t\u0010\u0017\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\r\u0010\u000b¨\u0006\u0018"}, d2 = {"Lcom/vk/sdk/api/utils/dto/UtilsStatsSexAge;", "", "ageRange", "", "female", "", "male", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getAgeRange", "()Ljava/lang/String;", "getFemale", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getMale", "component1", "component2", "component3", "copy", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/utils/dto/UtilsStatsSexAge;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UtilsStatsSexAge {

    @SerializedName("age_range")
    private final String ageRange;

    @SerializedName("female")
    private final Integer female;

    @SerializedName("male")
    private final Integer male;

    public UtilsStatsSexAge() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ UtilsStatsSexAge copy$default(UtilsStatsSexAge utilsStatsSexAge, String str, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = utilsStatsSexAge.ageRange;
        }
        if ((i & 2) != 0) {
            num = utilsStatsSexAge.female;
        }
        if ((i & 4) != 0) {
            num2 = utilsStatsSexAge.male;
        }
        return utilsStatsSexAge.copy(str, num, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getAgeRange() {
        return this.ageRange;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getFemale() {
        return this.female;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getMale() {
        return this.male;
    }

    public final UtilsStatsSexAge copy(String ageRange, Integer female, Integer male) {
        return new UtilsStatsSexAge(ageRange, female, male);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UtilsStatsSexAge)) {
            return false;
        }
        UtilsStatsSexAge utilsStatsSexAge = (UtilsStatsSexAge) other;
        return Intrinsics.areEqual(this.ageRange, utilsStatsSexAge.ageRange) && Intrinsics.areEqual(this.female, utilsStatsSexAge.female) && Intrinsics.areEqual(this.male, utilsStatsSexAge.male);
    }

    public int hashCode() {
        String str = this.ageRange;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        Integer num = this.female;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.male;
        return iHashCode2 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "UtilsStatsSexAge(ageRange=" + this.ageRange + ", female=" + this.female + ", male=" + this.male + ')';
    }

    public UtilsStatsSexAge(String str, Integer num, Integer num2) {
        this.ageRange = str;
        this.female = num;
        this.male = num2;
    }

    public /* synthetic */ UtilsStatsSexAge(String str, Integer num, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : num2);
    }

    public final String getAgeRange() {
        return this.ageRange;
    }

    public final Integer getFemale() {
        return this.female;
    }

    public final Integer getMale() {
        return this.male;
    }
}
