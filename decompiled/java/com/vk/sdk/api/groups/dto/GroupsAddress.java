package com.vk.sdk.api.groups.dto;

import com.facebook.appevents.integrity.IntegrityManager;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsAddress.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0005\n\u0002\u0010\u0007\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b+\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001Bµ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0011\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0016J\t\u0010.\u001a\u00020\u0003HÆ\u0003J\u000b\u0010/\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u00100\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJ\u000b\u00101\u001a\u0004\u0018\u00010\u0011HÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u00103\u001a\u0004\u0018\u00010\u0014HÆ\u0003J\u0010\u00104\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJ\u000b\u00105\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u00106\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u00107\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJ\u0010\u00108\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJ\u0010\u00109\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJ\u0010\u0010:\u001a\u0004\u0018\u00010\u000bHÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010;\u001a\u0004\u0018\u00010\u000bHÆ\u0003¢\u0006\u0002\u0010\"J\u0010\u0010<\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001bJÀ\u0001\u0010=\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010>J\u0013\u0010?\u001a\u00020@2\b\u0010A\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010B\u001a\u00020\u0003HÖ\u0001J\t\u0010C\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0018R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0018R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b\u001a\u0010\u001bR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b\u001d\u0010\u001bR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b\u001e\u0010\u001bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u001a\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b!\u0010\"R\u001a\u0010\f\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010#\u001a\u0004\b$\u0010\"R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b%\u0010\u001bR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010\u0018R\u001a\u0010\u0015\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b'\u0010\u001bR\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001c\u001a\u0004\b(\u0010\u001bR\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00118\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010*R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b+\u0010\u0018R\u0018\u0010\u0013\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-¨\u0006D"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsAddress;", "", "id", "", "additionalAddress", "", IntegrityManager.INTEGRITY_TYPE_ADDRESS, "cityId", "countryId", "distance", "latitude", "", "longitude", "metroStationId", "phone", "timeOffset", "timetable", "Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetable;", "title", "workInfoStatus", "Lcom/vk/sdk/api/groups/dto/GroupsAddressWorkInfoStatus;", "placeId", "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetable;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsAddressWorkInfoStatus;Ljava/lang/Integer;)V", "getAdditionalAddress", "()Ljava/lang/String;", "getAddress", "getCityId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCountryId", "getDistance", "getId", "()I", "getLatitude", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getLongitude", "getMetroStationId", "getPhone", "getPlaceId", "getTimeOffset", "getTimetable", "()Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetable;", "getTitle", "getWorkInfoStatus", "()Lcom/vk/sdk/api/groups/dto/GroupsAddressWorkInfoStatus;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetable;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsAddressWorkInfoStatus;Ljava/lang/Integer;)Lcom/vk/sdk/api/groups/dto/GroupsAddress;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsAddress {

    @SerializedName("additional_address")
    private final String additionalAddress;

    @SerializedName(IntegrityManager.INTEGRITY_TYPE_ADDRESS)
    private final String address;

    @SerializedName("city_id")
    private final Integer cityId;

    @SerializedName("country_id")
    private final Integer countryId;

    @SerializedName("distance")
    private final Integer distance;

    @SerializedName("id")
    private final int id;

    @SerializedName("latitude")
    private final Float latitude;

    @SerializedName("longitude")
    private final Float longitude;

    @SerializedName("metro_station_id")
    private final Integer metroStationId;

    @SerializedName("phone")
    private final String phone;

    @SerializedName("place_id")
    private final Integer placeId;

    @SerializedName("time_offset")
    private final Integer timeOffset;

    @SerializedName("timetable")
    private final GroupsAddressTimetable timetable;

    @SerializedName("title")
    private final String title;

    @SerializedName("work_info_status")
    private final GroupsAddressWorkInfoStatus workInfoStatus;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getPhone() {
        return this.phone;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getTimeOffset() {
        return this.timeOffset;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final GroupsAddressTimetable getTimetable() {
        return this.timetable;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final GroupsAddressWorkInfoStatus getWorkInfoStatus() {
        return this.workInfoStatus;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getPlaceId() {
        return this.placeId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getAdditionalAddress() {
        return this.additionalAddress;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getAddress() {
        return this.address;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getCityId() {
        return this.cityId;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getCountryId() {
        return this.countryId;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getDistance() {
        return this.distance;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Float getLatitude() {
        return this.latitude;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Float getLongitude() {
        return this.longitude;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getMetroStationId() {
        return this.metroStationId;
    }

    public final GroupsAddress copy(int id, String additionalAddress, String address, Integer cityId, Integer countryId, Integer distance, Float latitude, Float longitude, Integer metroStationId, String phone, Integer timeOffset, GroupsAddressTimetable timetable, String title, GroupsAddressWorkInfoStatus workInfoStatus, Integer placeId) {
        return new GroupsAddress(id, additionalAddress, address, cityId, countryId, distance, latitude, longitude, metroStationId, phone, timeOffset, timetable, title, workInfoStatus, placeId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsAddress)) {
            return false;
        }
        GroupsAddress groupsAddress = (GroupsAddress) other;
        return this.id == groupsAddress.id && Intrinsics.areEqual(this.additionalAddress, groupsAddress.additionalAddress) && Intrinsics.areEqual(this.address, groupsAddress.address) && Intrinsics.areEqual(this.cityId, groupsAddress.cityId) && Intrinsics.areEqual(this.countryId, groupsAddress.countryId) && Intrinsics.areEqual(this.distance, groupsAddress.distance) && Intrinsics.areEqual((Object) this.latitude, (Object) groupsAddress.latitude) && Intrinsics.areEqual((Object) this.longitude, (Object) groupsAddress.longitude) && Intrinsics.areEqual(this.metroStationId, groupsAddress.metroStationId) && Intrinsics.areEqual(this.phone, groupsAddress.phone) && Intrinsics.areEqual(this.timeOffset, groupsAddress.timeOffset) && Intrinsics.areEqual(this.timetable, groupsAddress.timetable) && Intrinsics.areEqual(this.title, groupsAddress.title) && this.workInfoStatus == groupsAddress.workInfoStatus && Intrinsics.areEqual(this.placeId, groupsAddress.placeId);
    }

    public int hashCode() {
        int i = this.id * 31;
        String str = this.additionalAddress;
        int iHashCode = (i + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.address;
        int iHashCode2 = (iHashCode + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num = this.cityId;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.countryId;
        int iHashCode4 = (iHashCode3 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.distance;
        int iHashCode5 = (iHashCode4 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Float f = this.latitude;
        int iHashCode6 = (iHashCode5 + (f == null ? 0 : f.hashCode())) * 31;
        Float f2 = this.longitude;
        int iHashCode7 = (iHashCode6 + (f2 == null ? 0 : f2.hashCode())) * 31;
        Integer num4 = this.metroStationId;
        int iHashCode8 = (iHashCode7 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str3 = this.phone;
        int iHashCode9 = (iHashCode8 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Integer num5 = this.timeOffset;
        int iHashCode10 = (iHashCode9 + (num5 == null ? 0 : num5.hashCode())) * 31;
        GroupsAddressTimetable groupsAddressTimetable = this.timetable;
        int iHashCode11 = (iHashCode10 + (groupsAddressTimetable == null ? 0 : groupsAddressTimetable.hashCode())) * 31;
        String str4 = this.title;
        int iHashCode12 = (iHashCode11 + (str4 == null ? 0 : str4.hashCode())) * 31;
        GroupsAddressWorkInfoStatus groupsAddressWorkInfoStatus = this.workInfoStatus;
        int iHashCode13 = (iHashCode12 + (groupsAddressWorkInfoStatus == null ? 0 : groupsAddressWorkInfoStatus.hashCode())) * 31;
        Integer num6 = this.placeId;
        return iHashCode13 + (num6 != null ? num6.hashCode() : 0);
    }

    public String toString() {
        return "GroupsAddress(id=" + this.id + ", additionalAddress=" + this.additionalAddress + ", address=" + this.address + ", cityId=" + this.cityId + ", countryId=" + this.countryId + ", distance=" + this.distance + ", latitude=" + this.latitude + ", longitude=" + this.longitude + ", metroStationId=" + this.metroStationId + ", phone=" + this.phone + ", timeOffset=" + this.timeOffset + ", timetable=" + this.timetable + ", title=" + this.title + ", workInfoStatus=" + this.workInfoStatus + ", placeId=" + this.placeId + ')';
    }

    public GroupsAddress(int i, String str, String str2, Integer num, Integer num2, Integer num3, Float f, Float f2, Integer num4, String str3, Integer num5, GroupsAddressTimetable groupsAddressTimetable, String str4, GroupsAddressWorkInfoStatus groupsAddressWorkInfoStatus, Integer num6) {
        this.id = i;
        this.additionalAddress = str;
        this.address = str2;
        this.cityId = num;
        this.countryId = num2;
        this.distance = num3;
        this.latitude = f;
        this.longitude = f2;
        this.metroStationId = num4;
        this.phone = str3;
        this.timeOffset = num5;
        this.timetable = groupsAddressTimetable;
        this.title = str4;
        this.workInfoStatus = groupsAddressWorkInfoStatus;
        this.placeId = num6;
    }

    public /* synthetic */ GroupsAddress(int i, String str, String str2, Integer num, Integer num2, Integer num3, Float f, Float f2, Integer num4, String str3, Integer num5, GroupsAddressTimetable groupsAddressTimetable, String str4, GroupsAddressWorkInfoStatus groupsAddressWorkInfoStatus, Integer num6, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : str, (i2 & 4) != 0 ? null : str2, (i2 & 8) != 0 ? null : num, (i2 & 16) != 0 ? null : num2, (i2 & 32) != 0 ? null : num3, (i2 & 64) != 0 ? null : f, (i2 & 128) != 0 ? null : f2, (i2 & 256) != 0 ? null : num4, (i2 & 512) != 0 ? null : str3, (i2 & 1024) != 0 ? null : num5, (i2 & 2048) != 0 ? null : groupsAddressTimetable, (i2 & 4096) != 0 ? null : str4, (i2 & 8192) != 0 ? null : groupsAddressWorkInfoStatus, (i2 & 16384) == 0 ? num6 : null);
    }

    public final int getId() {
        return this.id;
    }

    public final String getAdditionalAddress() {
        return this.additionalAddress;
    }

    public final String getAddress() {
        return this.address;
    }

    public final Integer getCityId() {
        return this.cityId;
    }

    public final Integer getCountryId() {
        return this.countryId;
    }

    public final Integer getDistance() {
        return this.distance;
    }

    public final Float getLatitude() {
        return this.latitude;
    }

    public final Float getLongitude() {
        return this.longitude;
    }

    public final Integer getMetroStationId() {
        return this.metroStationId;
    }

    public final String getPhone() {
        return this.phone;
    }

    public final Integer getTimeOffset() {
        return this.timeOffset;
    }

    public final GroupsAddressTimetable getTimetable() {
        return this.timetable;
    }

    public final String getTitle() {
        return this.title;
    }

    public final GroupsAddressWorkInfoStatus getWorkInfoStatus() {
        return this.workInfoStatus;
    }

    public final Integer getPlaceId() {
        return this.placeId;
    }
}
