package com.vk.sdk.api.secure.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SecureTokenChecked.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0007HÆ\u0003J>\u0010\u0014\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u0015J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001a\u001a\u00020\u001bHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\t\u0010\nR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\f\u0010\nR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000b\u001a\u0004\b\r\u0010\nR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000f¨\u0006\u001c"}, d2 = {"Lcom/vk/sdk/api/secure/dto/SecureTokenChecked;", "", "date", "", "expire", "success", "userId", "Lcom/vk/dto/common/id/UserId;", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;)V", "getDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getExpire", "getSuccess", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;)Lcom/vk/sdk/api/secure/dto/SecureTokenChecked;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class SecureTokenChecked {

    @SerializedName("date")
    private final Integer date;

    @SerializedName("expire")
    private final Integer expire;

    @SerializedName("success")
    private final Integer success;

    @SerializedName("user_id")
    private final UserId userId;

    public SecureTokenChecked() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ SecureTokenChecked copy$default(SecureTokenChecked secureTokenChecked, Integer num, Integer num2, Integer num3, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            num = secureTokenChecked.date;
        }
        if ((i & 2) != 0) {
            num2 = secureTokenChecked.expire;
        }
        if ((i & 4) != 0) {
            num3 = secureTokenChecked.success;
        }
        if ((i & 8) != 0) {
            userId = secureTokenChecked.userId;
        }
        return secureTokenChecked.copy(num, num2, num3, userId);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getExpire() {
        return this.expire;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getSuccess() {
        return this.success;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    public final SecureTokenChecked copy(Integer date, Integer expire, Integer success, UserId userId) {
        return new SecureTokenChecked(date, expire, success, userId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof SecureTokenChecked)) {
            return false;
        }
        SecureTokenChecked secureTokenChecked = (SecureTokenChecked) other;
        return Intrinsics.areEqual(this.date, secureTokenChecked.date) && Intrinsics.areEqual(this.expire, secureTokenChecked.expire) && Intrinsics.areEqual(this.success, secureTokenChecked.success) && Intrinsics.areEqual(this.userId, secureTokenChecked.userId);
    }

    public int hashCode() {
        Integer num = this.date;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.expire;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.success;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        UserId userId = this.userId;
        return iHashCode3 + (userId != null ? userId.hashCode() : 0);
    }

    public String toString() {
        return "SecureTokenChecked(date=" + this.date + ", expire=" + this.expire + ", success=" + this.success + ", userId=" + this.userId + ')';
    }

    public SecureTokenChecked(Integer num, Integer num2, Integer num3, UserId userId) {
        this.date = num;
        this.expire = num2;
        this.success = num3;
        this.userId = userId;
    }

    public /* synthetic */ SecureTokenChecked(Integer num, Integer num2, Integer num3, UserId userId, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : userId);
    }

    public final Integer getDate() {
        return this.date;
    }

    public final Integer getExpire() {
        return this.expire;
    }

    public final Integer getSuccess() {
        return this.success;
    }

    public final UserId getUserId() {
        return this.userId;
    }
}
