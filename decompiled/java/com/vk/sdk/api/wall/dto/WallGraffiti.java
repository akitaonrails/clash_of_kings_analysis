package com.vk.sdk.api.wall.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallGraffiti.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\tJ\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0007HÆ\u0003J>\u0010\u0016\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u0017J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001c\u001a\u00020\u0007HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0010¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallGraffiti;", "", "id", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "photo200", "", "photo586", "(Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;)V", "getId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhoto200", "()Ljava/lang/String;", "getPhoto586", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/sdk/api/wall/dto/WallGraffiti;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallGraffiti {

    @SerializedName("id")
    private final Integer id;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photo_200")
    private final String photo200;

    @SerializedName("photo_586")
    private final String photo586;

    public WallGraffiti() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ WallGraffiti copy$default(WallGraffiti wallGraffiti, Integer num, UserId userId, String str, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = wallGraffiti.id;
        }
        if ((i & 2) != 0) {
            userId = wallGraffiti.ownerId;
        }
        if ((i & 4) != 0) {
            str = wallGraffiti.photo200;
        }
        if ((i & 8) != 0) {
            str2 = wallGraffiti.photo586;
        }
        return wallGraffiti.copy(num, userId, str, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getPhoto200() {
        return this.photo200;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getPhoto586() {
        return this.photo586;
    }

    public final WallGraffiti copy(Integer id, UserId ownerId, String photo200, String photo586) {
        return new WallGraffiti(id, ownerId, photo200, photo586);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallGraffiti)) {
            return false;
        }
        WallGraffiti wallGraffiti = (WallGraffiti) other;
        return Intrinsics.areEqual(this.id, wallGraffiti.id) && Intrinsics.areEqual(this.ownerId, wallGraffiti.ownerId) && Intrinsics.areEqual(this.photo200, wallGraffiti.photo200) && Intrinsics.areEqual(this.photo586, wallGraffiti.photo586);
    }

    public int hashCode() {
        Integer num = this.id;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        UserId userId = this.ownerId;
        int iHashCode2 = (iHashCode + (userId == null ? 0 : userId.hashCode())) * 31;
        String str = this.photo200;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.photo586;
        return iHashCode3 + (str2 != null ? str2.hashCode() : 0);
    }

    public String toString() {
        return "WallGraffiti(id=" + this.id + ", ownerId=" + this.ownerId + ", photo200=" + this.photo200 + ", photo586=" + this.photo586 + ')';
    }

    public WallGraffiti(Integer num, UserId userId, String str, String str2) {
        this.id = num;
        this.ownerId = userId;
        this.photo200 = str;
        this.photo586 = str2;
    }

    public /* synthetic */ WallGraffiti(Integer num, UserId userId, String str, String str2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : userId, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : str2);
    }

    public final Integer getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getPhoto200() {
        return this.photo200;
    }

    public final String getPhoto586() {
        return this.photo586;
    }
}
