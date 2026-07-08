package com.vk.sdk.api.users.dto;

import com.google.firebase.messaging.Constants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersMilitary.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0018\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\nJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000eJP\u0010\u001b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u001cJ\u0013\u0010\u001d\u001a\u00020\u001e2\b\u0010\u001f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010 \u001a\u00020\u0003HÖ\u0001J\t\u0010!\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\r\u0010\u000eR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\u0010\u0010\u000eR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\fR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\u0014\u0010\u000e¨\u0006\""}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersMilitary;", "", "countryId", "", "unit", "", "unitId", Constants.MessagePayloadKeys.FROM, "id", "until", "(ILjava/lang/String;ILjava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCountryId", "()I", "getFrom", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getId", "getUnit", "()Ljava/lang/String;", "getUnitId", "getUntil", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(ILjava/lang/String;ILjava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/users/dto/UsersMilitary;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersMilitary {

    @SerializedName("country_id")
    private final int countryId;

    @SerializedName(Constants.MessagePayloadKeys.FROM)
    private final Integer from;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("unit")
    private final String unit;

    @SerializedName("unit_id")
    private final int unitId;

    @SerializedName("until")
    private final Integer until;

    public static /* synthetic */ UsersMilitary copy$default(UsersMilitary usersMilitary, int i, String str, int i2, Integer num, Integer num2, Integer num3, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = usersMilitary.countryId;
        }
        if ((i3 & 2) != 0) {
            str = usersMilitary.unit;
        }
        String str2 = str;
        if ((i3 & 4) != 0) {
            i2 = usersMilitary.unitId;
        }
        int i4 = i2;
        if ((i3 & 8) != 0) {
            num = usersMilitary.from;
        }
        Integer num4 = num;
        if ((i3 & 16) != 0) {
            num2 = usersMilitary.id;
        }
        Integer num5 = num2;
        if ((i3 & 32) != 0) {
            num3 = usersMilitary.until;
        }
        return usersMilitary.copy(i, str2, i4, num4, num5, num3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCountryId() {
        return this.countryId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getUnit() {
        return this.unit;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getUnitId() {
        return this.unitId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getFrom() {
        return this.from;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getUntil() {
        return this.until;
    }

    public final UsersMilitary copy(int countryId, String unit, int unitId, Integer from, Integer id, Integer until) {
        Intrinsics.checkNotNullParameter(unit, "unit");
        return new UsersMilitary(countryId, unit, unitId, from, id, until);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersMilitary)) {
            return false;
        }
        UsersMilitary usersMilitary = (UsersMilitary) other;
        return this.countryId == usersMilitary.countryId && Intrinsics.areEqual(this.unit, usersMilitary.unit) && this.unitId == usersMilitary.unitId && Intrinsics.areEqual(this.from, usersMilitary.from) && Intrinsics.areEqual(this.id, usersMilitary.id) && Intrinsics.areEqual(this.until, usersMilitary.until);
    }

    public int hashCode() {
        int iHashCode = ((((this.countryId * 31) + this.unit.hashCode()) * 31) + this.unitId) * 31;
        Integer num = this.from;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.id;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.until;
        return iHashCode3 + (num3 != null ? num3.hashCode() : 0);
    }

    public String toString() {
        return "UsersMilitary(countryId=" + this.countryId + ", unit=" + this.unit + ", unitId=" + this.unitId + ", from=" + this.from + ", id=" + this.id + ", until=" + this.until + ')';
    }

    public UsersMilitary(int i, String unit, int i2, Integer num, Integer num2, Integer num3) {
        Intrinsics.checkNotNullParameter(unit, "unit");
        this.countryId = i;
        this.unit = unit;
        this.unitId = i2;
        this.from = num;
        this.id = num2;
        this.until = num3;
    }

    public /* synthetic */ UsersMilitary(int i, String str, int i2, Integer num, Integer num2, Integer num3, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, str, i2, (i3 & 8) != 0 ? null : num, (i3 & 16) != 0 ? null : num2, (i3 & 32) != 0 ? null : num3);
    }

    public final int getCountryId() {
        return this.countryId;
    }

    public final String getUnit() {
        return this.unit;
    }

    public final int getUnitId() {
        return this.unitId;
    }

    public final Integer getFrom() {
        return this.from;
    }

    public final Integer getId() {
        return this.id;
    }

    public final Integer getUntil() {
        return this.until;
    }
}
