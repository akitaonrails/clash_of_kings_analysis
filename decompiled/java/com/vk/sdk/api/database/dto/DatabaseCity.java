package com.vk.sdk.api.database.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DatabaseCity.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0013\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\nJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010\u0017\u001a\u0004\u0018\u00010\bHÆ\u0003¢\u0006\u0002\u0010\u000eJ\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003JJ\u0010\u0019\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u001aJ\u0013\u0010\u001b\u001a\u00020\u001c2\b\u0010\u001d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001e\u001a\u00020\bHÖ\u0001J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\fR\u0018\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\f¨\u0006 "}, d2 = {"Lcom/vk/sdk/api/database/dto/DatabaseCity;", "", "area", "", "region", "important", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "id", "", "title", "(Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;)V", "getArea", "()Ljava/lang/String;", "getId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getImportant", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getRegion", "getTitle", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/database/dto/DatabaseCity;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DatabaseCity {

    @SerializedName("area")
    private final String area;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("important")
    private final BaseBoolInt important;

    @SerializedName("region")
    private final String region;

    @SerializedName("title")
    private final String title;

    public DatabaseCity() {
        this(null, null, null, null, null, 31, null);
    }

    public static /* synthetic */ DatabaseCity copy$default(DatabaseCity databaseCity, String str, String str2, BaseBoolInt baseBoolInt, Integer num, String str3, int i, Object obj) {
        if ((i & 1) != 0) {
            str = databaseCity.area;
        }
        if ((i & 2) != 0) {
            str2 = databaseCity.region;
        }
        String str4 = str2;
        if ((i & 4) != 0) {
            baseBoolInt = databaseCity.important;
        }
        BaseBoolInt baseBoolInt2 = baseBoolInt;
        if ((i & 8) != 0) {
            num = databaseCity.id;
        }
        Integer num2 = num;
        if ((i & 16) != 0) {
            str3 = databaseCity.title;
        }
        return databaseCity.copy(str, str4, baseBoolInt2, num2, str3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getArea() {
        return this.area;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getRegion() {
        return this.region;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BaseBoolInt getImportant() {
        return this.important;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    public final DatabaseCity copy(String area, String region, BaseBoolInt important, Integer id, String title) {
        return new DatabaseCity(area, region, important, id, title);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DatabaseCity)) {
            return false;
        }
        DatabaseCity databaseCity = (DatabaseCity) other;
        return Intrinsics.areEqual(this.area, databaseCity.area) && Intrinsics.areEqual(this.region, databaseCity.region) && this.important == databaseCity.important && Intrinsics.areEqual(this.id, databaseCity.id) && Intrinsics.areEqual(this.title, databaseCity.title);
    }

    public int hashCode() {
        String str = this.area;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        String str2 = this.region;
        int iHashCode2 = (iHashCode + (str2 == null ? 0 : str2.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.important;
        int iHashCode3 = (iHashCode2 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        Integer num = this.id;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        String str3 = this.title;
        return iHashCode4 + (str3 != null ? str3.hashCode() : 0);
    }

    public String toString() {
        return "DatabaseCity(area=" + this.area + ", region=" + this.region + ", important=" + this.important + ", id=" + this.id + ", title=" + this.title + ')';
    }

    public DatabaseCity(String str, String str2, BaseBoolInt baseBoolInt, Integer num, String str3) {
        this.area = str;
        this.region = str2;
        this.important = baseBoolInt;
        this.id = num;
        this.title = str3;
    }

    public /* synthetic */ DatabaseCity(String str, String str2, BaseBoolInt baseBoolInt, Integer num, String str3, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : str2, (i & 4) != 0 ? null : baseBoolInt, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : str3);
    }

    public final String getArea() {
        return this.area;
    }

    public final String getRegion() {
        return this.region;
    }

    public final BaseBoolInt getImportant() {
        return this.important;
    }

    public final Integer getId() {
        return this.id;
    }

    public final String getTitle() {
        return this.title;
    }
}
