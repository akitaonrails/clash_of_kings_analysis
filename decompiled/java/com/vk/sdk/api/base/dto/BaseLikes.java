package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseLikes.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u000b\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003J&\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseLikes;", "", "count", "", "userLikes", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "(Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getUserLikes", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "component1", "component2", "copy", "(Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;)Lcom/vk/sdk/api/base/dto/BaseLikes;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseLikes {

    @SerializedName("count")
    private final Integer count;

    @SerializedName("user_likes")
    private final BaseBoolInt userLikes;

    /* JADX WARN: Multi-variable type inference failed */
    public BaseLikes() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ BaseLikes copy$default(BaseLikes baseLikes, Integer num, BaseBoolInt baseBoolInt, int i, Object obj) {
        if ((i & 1) != 0) {
            num = baseLikes.count;
        }
        if ((i & 2) != 0) {
            baseBoolInt = baseLikes.userLikes;
        }
        return baseLikes.copy(num, baseBoolInt);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final BaseBoolInt getUserLikes() {
        return this.userLikes;
    }

    public final BaseLikes copy(Integer count, BaseBoolInt userLikes) {
        return new BaseLikes(count, userLikes);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseLikes)) {
            return false;
        }
        BaseLikes baseLikes = (BaseLikes) other;
        return Intrinsics.areEqual(this.count, baseLikes.count) && this.userLikes == baseLikes.userLikes;
    }

    public int hashCode() {
        Integer num = this.count;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        BaseBoolInt baseBoolInt = this.userLikes;
        return iHashCode + (baseBoolInt != null ? baseBoolInt.hashCode() : 0);
    }

    public String toString() {
        return "BaseLikes(count=" + this.count + ", userLikes=" + this.userLikes + ')';
    }

    public BaseLikes(Integer num, BaseBoolInt baseBoolInt) {
        this.count = num;
        this.userLikes = baseBoolInt;
    }

    public /* synthetic */ BaseLikes(Integer num, BaseBoolInt baseBoolInt, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : baseBoolInt);
    }

    public final Integer getCount() {
        return this.count;
    }

    public final BaseBoolInt getUserLikes() {
        return this.userLikes;
    }
}
