package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseRepostsInfo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B1\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0007J\t\u0010\u000f\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ<\u0010\u0013\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0014J\u0013\u0010\u0015\u001a\u00020\u00162\b\u0010\u0017\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0018\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0019\u001a\u00020\u001aHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\r\u0010\u000bR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u000e\u0010\u000b¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "", "count", "", "wallCount", "mailCount", "userReposted", "(ILjava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getCount", "()I", "getMailCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getUserReposted", "getWallCount", "component1", "component2", "component3", "component4", "copy", "(ILjava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseRepostsInfo {

    @SerializedName("count")
    private final int count;

    @SerializedName("mail_count")
    private final Integer mailCount;

    @SerializedName("user_reposted")
    private final Integer userReposted;

    @SerializedName("wall_count")
    private final Integer wallCount;

    public static /* synthetic */ BaseRepostsInfo copy$default(BaseRepostsInfo baseRepostsInfo, int i, Integer num, Integer num2, Integer num3, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = baseRepostsInfo.count;
        }
        if ((i2 & 2) != 0) {
            num = baseRepostsInfo.wallCount;
        }
        if ((i2 & 4) != 0) {
            num2 = baseRepostsInfo.mailCount;
        }
        if ((i2 & 8) != 0) {
            num3 = baseRepostsInfo.userReposted;
        }
        return baseRepostsInfo.copy(i, num, num2, num3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getWallCount() {
        return this.wallCount;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getMailCount() {
        return this.mailCount;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getUserReposted() {
        return this.userReposted;
    }

    public final BaseRepostsInfo copy(int count, Integer wallCount, Integer mailCount, Integer userReposted) {
        return new BaseRepostsInfo(count, wallCount, mailCount, userReposted);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseRepostsInfo)) {
            return false;
        }
        BaseRepostsInfo baseRepostsInfo = (BaseRepostsInfo) other;
        return this.count == baseRepostsInfo.count && Intrinsics.areEqual(this.wallCount, baseRepostsInfo.wallCount) && Intrinsics.areEqual(this.mailCount, baseRepostsInfo.mailCount) && Intrinsics.areEqual(this.userReposted, baseRepostsInfo.userReposted);
    }

    public int hashCode() {
        int i = this.count * 31;
        Integer num = this.wallCount;
        int iHashCode = (i + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.mailCount;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.userReposted;
        return iHashCode2 + (num3 != null ? num3.hashCode() : 0);
    }

    public String toString() {
        return "BaseRepostsInfo(count=" + this.count + ", wallCount=" + this.wallCount + ", mailCount=" + this.mailCount + ", userReposted=" + this.userReposted + ')';
    }

    public BaseRepostsInfo(int i, Integer num, Integer num2, Integer num3) {
        this.count = i;
        this.wallCount = num;
        this.mailCount = num2;
        this.userReposted = num3;
    }

    public /* synthetic */ BaseRepostsInfo(int i, Integer num, Integer num2, Integer num3, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : num, (i2 & 4) != 0 ? null : num2, (i2 & 8) != 0 ? null : num3);
    }

    public final int getCount() {
        return this.count;
    }

    public final Integer getWallCount() {
        return this.wallCount;
    }

    public final Integer getMailCount() {
        return this.mailCount;
    }

    public final Integer getUserReposted() {
        return this.userReposted;
    }
}
