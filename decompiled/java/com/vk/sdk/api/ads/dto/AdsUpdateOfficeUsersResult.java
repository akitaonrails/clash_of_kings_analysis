package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseError;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsUpdateOfficeUsersResult.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B!\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\t\u0010\u000e\u001a\u00020\u0003HÆ\u0003J\t\u0010\u000f\u001a\u00020\u0005HÆ\u0003J\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0007HÆ\u0003J)\u0010\u0011\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0012\u001a\u00020\u00052\b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0004\u0010\u000bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0018"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsUpdateOfficeUsersResult;", "", "userId", "Lcom/vk/dto/common/id/UserId;", "isSuccess", "", "error", "Lcom/vk/sdk/api/base/dto/BaseError;", "(Lcom/vk/dto/common/id/UserId;ZLcom/vk/sdk/api/base/dto/BaseError;)V", "getError", "()Lcom/vk/sdk/api/base/dto/BaseError;", "()Z", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "component3", "copy", "equals", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsUpdateOfficeUsersResult {

    @SerializedName("error")
    private final BaseError error;

    @SerializedName("is_success")
    private final boolean isSuccess;

    @SerializedName("user_id")
    private final UserId userId;

    public static /* synthetic */ AdsUpdateOfficeUsersResult copy$default(AdsUpdateOfficeUsersResult adsUpdateOfficeUsersResult, UserId userId, boolean z, BaseError baseError, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = adsUpdateOfficeUsersResult.userId;
        }
        if ((i & 2) != 0) {
            z = adsUpdateOfficeUsersResult.isSuccess;
        }
        if ((i & 4) != 0) {
            baseError = adsUpdateOfficeUsersResult.error;
        }
        return adsUpdateOfficeUsersResult.copy(userId, z, baseError);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final boolean getIsSuccess() {
        return this.isSuccess;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BaseError getError() {
        return this.error;
    }

    public final AdsUpdateOfficeUsersResult copy(UserId userId, boolean isSuccess, BaseError error) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        return new AdsUpdateOfficeUsersResult(userId, isSuccess, error);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsUpdateOfficeUsersResult)) {
            return false;
        }
        AdsUpdateOfficeUsersResult adsUpdateOfficeUsersResult = (AdsUpdateOfficeUsersResult) other;
        return Intrinsics.areEqual(this.userId, adsUpdateOfficeUsersResult.userId) && this.isSuccess == adsUpdateOfficeUsersResult.isSuccess && Intrinsics.areEqual(this.error, adsUpdateOfficeUsersResult.error);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v1, types: [int] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r1v7 */
    public int hashCode() {
        int iHashCode = this.userId.hashCode() * 31;
        boolean z = this.isSuccess;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        int i = (iHashCode + r1) * 31;
        BaseError baseError = this.error;
        return i + (baseError == null ? 0 : baseError.hashCode());
    }

    public String toString() {
        return "AdsUpdateOfficeUsersResult(userId=" + this.userId + ", isSuccess=" + this.isSuccess + ", error=" + this.error + ')';
    }

    public AdsUpdateOfficeUsersResult(UserId userId, boolean z, BaseError baseError) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        this.userId = userId;
        this.isSuccess = z;
        this.error = baseError;
    }

    public /* synthetic */ AdsUpdateOfficeUsersResult(UserId userId, boolean z, BaseError baseError, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(userId, z, (i & 4) != 0 ? null : baseError);
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final boolean isSuccess() {
        return this.isSuccess;
    }

    public final BaseError getError() {
        return this.error;
    }
}
