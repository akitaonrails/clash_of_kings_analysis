package com.vk.sdk.api.wall.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BasePlace;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallGeo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\tJ\u000b\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003J>\u0010\u0016\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0017J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u0007HÖ\u0001J\t\u0010\u001c\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u000e\u0010\u000fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u000b¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallGeo;", "", "coordinates", "", "place", "Lcom/vk/sdk/api/base/dto/BasePlace;", "showmap", "", "type", "(Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePlace;Ljava/lang/Integer;Ljava/lang/String;)V", "getCoordinates", "()Ljava/lang/String;", "getPlace", "()Lcom/vk/sdk/api/base/dto/BasePlace;", "getShowmap", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getType", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePlace;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/wall/dto/WallGeo;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallGeo {

    @SerializedName("coordinates")
    private final String coordinates;

    @SerializedName("place")
    private final BasePlace place;

    @SerializedName("showmap")
    private final Integer showmap;

    @SerializedName("type")
    private final String type;

    public WallGeo() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ WallGeo copy$default(WallGeo wallGeo, String str, BasePlace basePlace, Integer num, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = wallGeo.coordinates;
        }
        if ((i & 2) != 0) {
            basePlace = wallGeo.place;
        }
        if ((i & 4) != 0) {
            num = wallGeo.showmap;
        }
        if ((i & 8) != 0) {
            str2 = wallGeo.type;
        }
        return wallGeo.copy(str, basePlace, num, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getCoordinates() {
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

    public final WallGeo copy(String coordinates, BasePlace place, Integer showmap, String type) {
        return new WallGeo(coordinates, place, showmap, type);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallGeo)) {
            return false;
        }
        WallGeo wallGeo = (WallGeo) other;
        return Intrinsics.areEqual(this.coordinates, wallGeo.coordinates) && Intrinsics.areEqual(this.place, wallGeo.place) && Intrinsics.areEqual(this.showmap, wallGeo.showmap) && Intrinsics.areEqual(this.type, wallGeo.type);
    }

    public int hashCode() {
        String str = this.coordinates;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        BasePlace basePlace = this.place;
        int iHashCode2 = (iHashCode + (basePlace == null ? 0 : basePlace.hashCode())) * 31;
        Integer num = this.showmap;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        String str2 = this.type;
        return iHashCode3 + (str2 != null ? str2.hashCode() : 0);
    }

    public String toString() {
        return "WallGeo(coordinates=" + this.coordinates + ", place=" + this.place + ", showmap=" + this.showmap + ", type=" + this.type + ')';
    }

    public WallGeo(String str, BasePlace basePlace, Integer num, String str2) {
        this.coordinates = str;
        this.place = basePlace;
        this.showmap = num;
        this.type = str2;
    }

    public /* synthetic */ WallGeo(String str, BasePlace basePlace, Integer num, String str2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : basePlace, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : str2);
    }

    public final String getCoordinates() {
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
