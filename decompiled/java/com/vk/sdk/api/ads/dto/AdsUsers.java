package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsUsers.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001b\u0012\f\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006¢\u0006\u0002\u0010\u0007J\u000f\u0010\f\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003HÆ\u0003J\t\u0010\r\u001a\u00020\u0006HÆ\u0003J#\u0010\u000e\u001a\u00020\u00002\u000e\b\u0002\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u0006HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u001c\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsUsers;", "", "accesses", "", "Lcom/vk/sdk/api/ads/dto/AdsAccesses;", "userId", "Lcom/vk/dto/common/id/UserId;", "(Ljava/util/List;Lcom/vk/dto/common/id/UserId;)V", "getAccesses", "()Ljava/util/List;", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsUsers {

    @SerializedName("accesses")
    private final List<AdsAccesses> accesses;

    @SerializedName("user_id")
    private final UserId userId;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ AdsUsers copy$default(AdsUsers adsUsers, List list, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            list = adsUsers.accesses;
        }
        if ((i & 2) != 0) {
            userId = adsUsers.userId;
        }
        return adsUsers.copy(list, userId);
    }

    public final List<AdsAccesses> component1() {
        return this.accesses;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    public final AdsUsers copy(List<AdsAccesses> accesses, UserId userId) {
        Intrinsics.checkNotNullParameter(accesses, "accesses");
        Intrinsics.checkNotNullParameter(userId, "userId");
        return new AdsUsers(accesses, userId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsUsers)) {
            return false;
        }
        AdsUsers adsUsers = (AdsUsers) other;
        return Intrinsics.areEqual(this.accesses, adsUsers.accesses) && Intrinsics.areEqual(this.userId, adsUsers.userId);
    }

    public int hashCode() {
        return (this.accesses.hashCode() * 31) + this.userId.hashCode();
    }

    public String toString() {
        return "AdsUsers(accesses=" + this.accesses + ", userId=" + this.userId + ')';
    }

    public AdsUsers(List<AdsAccesses> accesses, UserId userId) {
        Intrinsics.checkNotNullParameter(accesses, "accesses");
        Intrinsics.checkNotNullParameter(userId, "userId");
        this.accesses = accesses;
        this.userId = userId;
    }

    public final List<AdsAccesses> getAccesses() {
        return this.accesses;
    }

    public final UserId getUserId() {
        return this.userId;
    }
}
