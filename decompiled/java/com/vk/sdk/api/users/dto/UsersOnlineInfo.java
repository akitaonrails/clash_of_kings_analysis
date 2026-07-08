package com.vk.sdk.api.users.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersOnlineInfo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0017\n\u0002\u0010\u000e\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001:\u0001#BI\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n¢\u0006\u0002\u0010\u000bJ\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u001b\u001a\u0004\u0018\u00010\nHÆ\u0003JT\u0010\u001c\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\nHÆ\u0001¢\u0006\u0002\u0010\u001dJ\u0013\u0010\u001e\u001a\u00020\u00032\b\u0010\u001f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010 \u001a\u00020\u0005HÖ\u0001J\t\u0010!\u001a\u00020\"HÖ\u0001R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\b\u0010\u000fR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u0006\u0010\u000fR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0011\u0010\rR\u0018\u0010\t\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015¨\u0006$"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersOnlineInfo;", "", "visible", "", "lastSeen", "", "isOnline", "appId", "isMobile", "status", "Lcom/vk/sdk/api/users/dto/UsersOnlineInfo$Status;", "(ZLjava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/users/dto/UsersOnlineInfo$Status;)V", "getAppId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getLastSeen", "getStatus", "()Lcom/vk/sdk/api/users/dto/UsersOnlineInfo$Status;", "getVisible", "()Z", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(ZLjava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Boolean;Lcom/vk/sdk/api/users/dto/UsersOnlineInfo$Status;)Lcom/vk/sdk/api/users/dto/UsersOnlineInfo;", "equals", "other", "hashCode", "toString", "", "Status", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersOnlineInfo {

    @SerializedName("app_id")
    private final Integer appId;

    @SerializedName("is_mobile")
    private final Boolean isMobile;

    @SerializedName("is_online")
    private final Boolean isOnline;

    @SerializedName("last_seen")
    private final Integer lastSeen;

    @SerializedName("status")
    private final Status status;

    @SerializedName("visible")
    private final boolean visible;

    public static /* synthetic */ UsersOnlineInfo copy$default(UsersOnlineInfo usersOnlineInfo, boolean z, Integer num, Boolean bool, Integer num2, Boolean bool2, Status status, int i, Object obj) {
        if ((i & 1) != 0) {
            z = usersOnlineInfo.visible;
        }
        if ((i & 2) != 0) {
            num = usersOnlineInfo.lastSeen;
        }
        Integer num3 = num;
        if ((i & 4) != 0) {
            bool = usersOnlineInfo.isOnline;
        }
        Boolean bool3 = bool;
        if ((i & 8) != 0) {
            num2 = usersOnlineInfo.appId;
        }
        Integer num4 = num2;
        if ((i & 16) != 0) {
            bool2 = usersOnlineInfo.isMobile;
        }
        Boolean bool4 = bool2;
        if ((i & 32) != 0) {
            status = usersOnlineInfo.status;
        }
        return usersOnlineInfo.copy(z, num3, bool3, num4, bool4, status);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final boolean getVisible() {
        return this.visible;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getLastSeen() {
        return this.lastSeen;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Boolean getIsOnline() {
        return this.isOnline;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getAppId() {
        return this.appId;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Boolean getIsMobile() {
        return this.isMobile;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Status getStatus() {
        return this.status;
    }

    public final UsersOnlineInfo copy(boolean visible, Integer lastSeen, Boolean isOnline, Integer appId, Boolean isMobile, Status status) {
        return new UsersOnlineInfo(visible, lastSeen, isOnline, appId, isMobile, status);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersOnlineInfo)) {
            return false;
        }
        UsersOnlineInfo usersOnlineInfo = (UsersOnlineInfo) other;
        return this.visible == usersOnlineInfo.visible && Intrinsics.areEqual(this.lastSeen, usersOnlineInfo.lastSeen) && Intrinsics.areEqual(this.isOnline, usersOnlineInfo.isOnline) && Intrinsics.areEqual(this.appId, usersOnlineInfo.appId) && Intrinsics.areEqual(this.isMobile, usersOnlineInfo.isMobile) && this.status == usersOnlineInfo.status;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v1, types: [int] */
    /* JADX WARN: Type inference failed for: r0v12 */
    /* JADX WARN: Type inference failed for: r0v13 */
    public int hashCode() {
        boolean z = this.visible;
        ?? r0 = z;
        if (z) {
            r0 = 1;
        }
        int i = r0 * 31;
        Integer num = this.lastSeen;
        int iHashCode = (i + (num == null ? 0 : num.hashCode())) * 31;
        Boolean bool = this.isOnline;
        int iHashCode2 = (iHashCode + (bool == null ? 0 : bool.hashCode())) * 31;
        Integer num2 = this.appId;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Boolean bool2 = this.isMobile;
        int iHashCode4 = (iHashCode3 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Status status = this.status;
        return iHashCode4 + (status != null ? status.hashCode() : 0);
    }

    public String toString() {
        return "UsersOnlineInfo(visible=" + this.visible + ", lastSeen=" + this.lastSeen + ", isOnline=" + this.isOnline + ", appId=" + this.appId + ", isMobile=" + this.isMobile + ", status=" + this.status + ')';
    }

    public UsersOnlineInfo(boolean z, Integer num, Boolean bool, Integer num2, Boolean bool2, Status status) {
        this.visible = z;
        this.lastSeen = num;
        this.isOnline = bool;
        this.appId = num2;
        this.isMobile = bool2;
        this.status = status;
    }

    public /* synthetic */ UsersOnlineInfo(boolean z, Integer num, Boolean bool, Integer num2, Boolean bool2, Status status, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(z, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : bool, (i & 8) != 0 ? null : num2, (i & 16) != 0 ? null : bool2, (i & 32) == 0 ? status : null);
    }

    public final boolean getVisible() {
        return this.visible;
    }

    public final Integer getLastSeen() {
        return this.lastSeen;
    }

    public final Boolean isOnline() {
        return this.isOnline;
    }

    public final Integer getAppId() {
        return this.appId;
    }

    public final Boolean isMobile() {
        return this.isMobile;
    }

    public final Status getStatus() {
        return this.status;
    }

    /* JADX INFO: compiled from: UsersOnlineInfo.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000b¨\u0006\f"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersOnlineInfo$Status;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "RECENTLY", "LAST_WEEK", "LAST_MONTH", "LONG_AGO", "NOT_SHOW", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Status {
        RECENTLY("recently"),
        LAST_WEEK("last_week"),
        LAST_MONTH("last_month"),
        LONG_AGO("long_ago"),
        NOT_SHOW("not_show");

        private final String value;

        Status(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
