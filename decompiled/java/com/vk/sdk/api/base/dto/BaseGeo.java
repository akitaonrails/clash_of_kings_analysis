package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseGeo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u0010J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\tHÆ\u0003J>\u0010\u0018\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u0019J\u0013\u0010\u001a\u001a\u00020\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001d\u001a\u00020\u0007HÖ\u0001J\t\u0010\u001e\u001a\u00020\tHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0011\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013¨\u0006\u001f"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseGeo;", "", "coordinates", "Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;", "place", "Lcom/vk/sdk/api/base/dto/BasePlace;", "showmap", "", "type", "", "(Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;Lcom/vk/sdk/api/base/dto/BasePlace;Ljava/lang/Integer;Ljava/lang/String;)V", "getCoordinates", "()Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;", "getPlace", "()Lcom/vk/sdk/api/base/dto/BasePlace;", "getShowmap", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getType", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "copy", "(Lcom/vk/sdk/api/base/dto/BaseGeoCoordinates;Lcom/vk/sdk/api/base/dto/BasePlace;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/base/dto/BaseGeo;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseGeo {

    @SerializedName("coordinates")
    private final BaseGeoCoordinates coordinates;

    @SerializedName("place")
    private final BasePlace place;

    @SerializedName("showmap")
    private final Integer showmap;

    @SerializedName("type")
    private final String type;

    public BaseGeo() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ BaseGeo copy$default(BaseGeo baseGeo, BaseGeoCoordinates baseGeoCoordinates, BasePlace basePlace, Integer num, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            baseGeoCoordinates = baseGeo.coordinates;
        }
        if ((i & 2) != 0) {
            basePlace = baseGeo.place;
        }
        if ((i & 4) != 0) {
            num = baseGeo.showmap;
        }
        if ((i & 8) != 0) {
            str = baseGeo.type;
        }
        return baseGeo.copy(baseGeoCoordinates, basePlace, num, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseGeoCoordinates getCoordinates() {
        return this.coordinates;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final BasePlace getPlace() {
        return this.place;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getShowmap() {
        return this.showmap;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getType() {
        return this.type;
    }

    public final BaseGeo copy(BaseGeoCoordinates coordinates, BasePlace place, Integer showmap, String type) {
        return new BaseGeo(coordinates, place, showmap, type);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseGeo)) {
            return false;
        }
        BaseGeo baseGeo = (BaseGeo) other;
        return Intrinsics.areEqual(this.coordinates, baseGeo.coordinates) && Intrinsics.areEqual(this.place, baseGeo.place) && Intrinsics.areEqual(this.showmap, baseGeo.showmap) && Intrinsics.areEqual(this.type, baseGeo.type);
    }

    public int hashCode() {
        BaseGeoCoordinates baseGeoCoordinates = this.coordinates;
        int iHashCode = (baseGeoCoordinates == null ? 0 : baseGeoCoordinates.hashCode()) * 31;
        BasePlace basePlace = this.place;
        int iHashCode2 = (iHashCode + (basePlace == null ? 0 : basePlace.hashCode())) * 31;
        Integer num = this.showmap;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        String str = this.type;
        return iHashCode3 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "BaseGeo(coordinates=" + this.coordinates + ", place=" + this.place + ", showmap=" + this.showmap + ", type=" + this.type + ')';
    }

    public BaseGeo(BaseGeoCoordinates baseGeoCoordinates, BasePlace basePlace, Integer num, String str) {
        this.coordinates = baseGeoCoordinates;
        this.place = basePlace;
        this.showmap = num;
        this.type = str;
    }

    public /* synthetic */ BaseGeo(BaseGeoCoordinates baseGeoCoordinates, BasePlace basePlace, Integer num, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseGeoCoordinates, (i & 2) != 0 ? null : basePlace, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : str);
    }

    public final BaseGeoCoordinates getCoordinates() {
        return this.coordinates;
    }

    public final BasePlace getPlace() {
        return this.place;
    }

    public final Integer getShowmap() {
        return this.showmap;
    }

    public final String getType() {
        return this.type;
    }
}
