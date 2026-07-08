package com.vk.sdk.api.friends.dto;

import com.google.android.gms.cast.MediaTrack;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: FriendsFriendExtendedStatus.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0012\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u0010\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\rJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\tHÆ\u0003J>\u0010\u0017\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u0018J\u0013\u0010\u0019\u001a\u00020\u00032\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001J\t\u0010\u001d\u001a\u00020\u0007HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0002\u0010\rR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/friends/dto/FriendsFriendExtendedStatus;", "", "isRequestUnread", "", "friendStatus", "Lcom/vk/sdk/api/friends/dto/FriendsFriendStatusStatus;", MediaTrack.ROLE_SIGN, "", "userId", "Lcom/vk/dto/common/id/UserId;", "(Ljava/lang/Boolean;Lcom/vk/sdk/api/friends/dto/FriendsFriendStatusStatus;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;)V", "getFriendStatus", "()Lcom/vk/sdk/api/friends/dto/FriendsFriendStatusStatus;", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getSign", "()Ljava/lang/String;", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/Boolean;Lcom/vk/sdk/api/friends/dto/FriendsFriendStatusStatus;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;)Lcom/vk/sdk/api/friends/dto/FriendsFriendExtendedStatus;", "equals", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class FriendsFriendExtendedStatus {

    @SerializedName("friend_status")
    private final FriendsFriendStatusStatus friendStatus;

    @SerializedName("is_request_unread")
    private final Boolean isRequestUnread;

    @SerializedName(MediaTrack.ROLE_SIGN)
    private final String sign;

    @SerializedName("user_id")
    private final UserId userId;

    public FriendsFriendExtendedStatus() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ FriendsFriendExtendedStatus copy$default(FriendsFriendExtendedStatus friendsFriendExtendedStatus, Boolean bool, FriendsFriendStatusStatus friendsFriendStatusStatus, String str, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            bool = friendsFriendExtendedStatus.isRequestUnread;
        }
        if ((i & 2) != 0) {
            friendsFriendStatusStatus = friendsFriendExtendedStatus.friendStatus;
        }
        if ((i & 4) != 0) {
            str = friendsFriendExtendedStatus.sign;
        }
        if ((i & 8) != 0) {
            userId = friendsFriendExtendedStatus.userId;
        }
        return friendsFriendExtendedStatus.copy(bool, friendsFriendStatusStatus, str, userId);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Boolean getIsRequestUnread() {
        return this.isRequestUnread;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final FriendsFriendStatusStatus getFriendStatus() {
        return this.friendStatus;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getSign() {
        return this.sign;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    public final FriendsFriendExtendedStatus copy(Boolean isRequestUnread, FriendsFriendStatusStatus friendStatus, String sign, UserId userId) {
        return new FriendsFriendExtendedStatus(isRequestUnread, friendStatus, sign, userId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof FriendsFriendExtendedStatus)) {
            return false;
        }
        FriendsFriendExtendedStatus friendsFriendExtendedStatus = (FriendsFriendExtendedStatus) other;
        return Intrinsics.areEqual(this.isRequestUnread, friendsFriendExtendedStatus.isRequestUnread) && this.friendStatus == friendsFriendExtendedStatus.friendStatus && Intrinsics.areEqual(this.sign, friendsFriendExtendedStatus.sign) && Intrinsics.areEqual(this.userId, friendsFriendExtendedStatus.userId);
    }

    public int hashCode() {
        Boolean bool = this.isRequestUnread;
        int iHashCode = (bool == null ? 0 : bool.hashCode()) * 31;
        FriendsFriendStatusStatus friendsFriendStatusStatus = this.friendStatus;
        int iHashCode2 = (iHashCode + (friendsFriendStatusStatus == null ? 0 : friendsFriendStatusStatus.hashCode())) * 31;
        String str = this.sign;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        UserId userId = this.userId;
        return iHashCode3 + (userId != null ? userId.hashCode() : 0);
    }

    public String toString() {
        return "FriendsFriendExtendedStatus(isRequestUnread=" + this.isRequestUnread + ", friendStatus=" + this.friendStatus + ", sign=" + this.sign + ", userId=" + this.userId + ')';
    }

    public FriendsFriendExtendedStatus(Boolean bool, FriendsFriendStatusStatus friendsFriendStatusStatus, String str, UserId userId) {
        this.isRequestUnread = bool;
        this.friendStatus = friendsFriendStatusStatus;
        this.sign = str;
        this.userId = userId;
    }

    public /* synthetic */ FriendsFriendExtendedStatus(Boolean bool, FriendsFriendStatusStatus friendsFriendStatusStatus, String str, UserId userId, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : bool, (i & 2) != 0 ? null : friendsFriendStatusStatus, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : userId);
    }

    public final Boolean isRequestUnread() {
        return this.isRequestUnread;
    }

    public final FriendsFriendStatusStatus getFriendStatus() {
        return this.friendStatus;
    }

    public final String getSign() {
        return this.sign;
    }

    public final UserId getUserId() {
        return this.userId;
    }
}
