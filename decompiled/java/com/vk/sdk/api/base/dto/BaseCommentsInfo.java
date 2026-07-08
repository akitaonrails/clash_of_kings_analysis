package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.wall.dto.WallWallpostCommentsDonut;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseCommentsInfo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0015\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u0013J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\tHÆ\u0003J>\u0010\u0019\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u001aJ\u0013\u0010\u001b\u001a\u00020\u00072\b\u0010\u001c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001d\u001a\u00020\u0005HÖ\u0001J\t\u0010\u001e\u001a\u00020\u001fHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0014\u001a\u0004\b\u0012\u0010\u0013¨\u0006 "}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseCommentsInfo;", "", "canPost", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "count", "", "groupsCanPost", "", "donut", "Lcom/vk/sdk/api/wall/dto/WallWallpostCommentsDonut;", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/wall/dto/WallWallpostCommentsDonut;)V", "getCanPost", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDonut", "()Lcom/vk/sdk/api/wall/dto/WallWallpostCommentsDonut;", "getGroupsCanPost", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "component1", "component2", "component3", "component4", "copy", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/wall/dto/WallWallpostCommentsDonut;)Lcom/vk/sdk/api/base/dto/BaseCommentsInfo;", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseCommentsInfo {

    @SerializedName("can_post")
    private final BaseBoolInt canPost;

    @SerializedName("count")
    private final Integer count;

    @SerializedName("donut")
    private final WallWallpostCommentsDonut donut;

    @SerializedName("groups_can_post")
    private final Boolean groupsCanPost;

    public BaseCommentsInfo() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ BaseCommentsInfo copy$default(BaseCommentsInfo baseCommentsInfo, BaseBoolInt baseBoolInt, Integer num, Boolean bool, WallWallpostCommentsDonut wallWallpostCommentsDonut, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = baseCommentsInfo.canPost;
        }
        if ((i & 2) != 0) {
            num = baseCommentsInfo.count;
        }
        if ((i & 4) != 0) {
            bool = baseCommentsInfo.groupsCanPost;
        }
        if ((i & 8) != 0) {
            wallWallpostCommentsDonut = baseCommentsInfo.donut;
        }
        return baseCommentsInfo.copy(baseBoolInt, num, bool, wallWallpostCommentsDonut);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getCanPost() {
        return this.canPost;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final WallWallpostCommentsDonut getDonut() {
        return this.donut;
    }

    public final BaseCommentsInfo copy(BaseBoolInt canPost, Integer count, Boolean groupsCanPost, WallWallpostCommentsDonut donut) {
        return new BaseCommentsInfo(canPost, count, groupsCanPost, donut);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseCommentsInfo)) {
            return false;
        }
        BaseCommentsInfo baseCommentsInfo = (BaseCommentsInfo) other;
        return this.canPost == baseCommentsInfo.canPost && Intrinsics.areEqual(this.count, baseCommentsInfo.count) && Intrinsics.areEqual(this.groupsCanPost, baseCommentsInfo.groupsCanPost) && Intrinsics.areEqual(this.donut, baseCommentsInfo.donut);
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.canPost;
        int iHashCode = (baseBoolInt == null ? 0 : baseBoolInt.hashCode()) * 31;
        Integer num = this.count;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Boolean bool = this.groupsCanPost;
        int iHashCode3 = (iHashCode2 + (bool == null ? 0 : bool.hashCode())) * 31;
        WallWallpostCommentsDonut wallWallpostCommentsDonut = this.donut;
        return iHashCode3 + (wallWallpostCommentsDonut != null ? wallWallpostCommentsDonut.hashCode() : 0);
    }

    public String toString() {
        return "BaseCommentsInfo(canPost=" + this.canPost + ", count=" + this.count + ", groupsCanPost=" + this.groupsCanPost + ", donut=" + this.donut + ')';
    }

    public BaseCommentsInfo(BaseBoolInt baseBoolInt, Integer num, Boolean bool, WallWallpostCommentsDonut wallWallpostCommentsDonut) {
        this.canPost = baseBoolInt;
        this.count = num;
        this.groupsCanPost = bool;
        this.donut = wallWallpostCommentsDonut;
    }

    public /* synthetic */ BaseCommentsInfo(BaseBoolInt baseBoolInt, Integer num, Boolean bool, WallWallpostCommentsDonut wallWallpostCommentsDonut, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : bool, (i & 8) != 0 ? null : wallWallpostCommentsDonut);
    }

    public final BaseBoolInt getCanPost() {
        return this.canPost;
    }

    public final Integer getCount() {
        return this.count;
    }

    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    public final WallWallpostCommentsDonut getDonut() {
        return this.donut;
    }
}
