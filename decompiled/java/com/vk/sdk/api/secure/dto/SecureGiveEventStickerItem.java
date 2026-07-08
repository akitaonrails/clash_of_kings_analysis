package com.vk.sdk.api.secure.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SecureGiveEventStickerItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/secure/dto/SecureGiveEventStickerItem;", "", "userId", "Lcom/vk/dto/common/id/UserId;", "status", "", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;)V", "getStatus", "()Ljava/lang/String;", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class SecureGiveEventStickerItem {

    @SerializedName("status")
    private final String status;

    @SerializedName("user_id")
    private final UserId userId;

    /* JADX WARN: Multi-variable type inference failed */
    public SecureGiveEventStickerItem() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ SecureGiveEventStickerItem copy$default(SecureGiveEventStickerItem secureGiveEventStickerItem, UserId userId, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = secureGiveEventStickerItem.userId;
        }
        if ((i & 2) != 0) {
            str = secureGiveEventStickerItem.status;
        }
        return secureGiveEventStickerItem.copy(userId, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getStatus() {
        return this.status;
    }

    public final SecureGiveEventStickerItem copy(UserId userId, String status) {
        return new SecureGiveEventStickerItem(userId, status);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof SecureGiveEventStickerItem)) {
            return false;
        }
        SecureGiveEventStickerItem secureGiveEventStickerItem = (SecureGiveEventStickerItem) other;
        return Intrinsics.areEqual(this.userId, secureGiveEventStickerItem.userId) && Intrinsics.areEqual(this.status, secureGiveEventStickerItem.status);
    }

    public int hashCode() {
        UserId userId = this.userId;
        int iHashCode = (userId == null ? 0 : userId.hashCode()) * 31;
        String str = this.status;
        return iHashCode + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "SecureGiveEventStickerItem(userId=" + this.userId + ", status=" + this.status + ')';
    }

    public SecureGiveEventStickerItem(UserId userId, String str) {
        this.userId = userId;
        this.status = str;
    }

    public /* synthetic */ SecureGiveEventStickerItem(UserId userId, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : userId, (i & 2) != 0 ? null : str);
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final String getStatus() {
        return this.status;
    }
}
