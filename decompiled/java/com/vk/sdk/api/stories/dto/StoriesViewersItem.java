package com.vk.sdk.api.stories.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.users.dto.UsersUserFull;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesViewersItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B!\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\t\u0010\u000e\u001a\u00020\u0003HÆ\u0003J\t\u0010\u000f\u001a\u00020\u0005HÆ\u0003J\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0007HÆ\u0003J)\u0010\u0011\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0012\u001a\u00020\u00032\b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0002\u0010\tR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0018"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesViewersItem;", "", "isLiked", "", "userId", "Lcom/vk/dto/common/id/UserId;", "user", "Lcom/vk/sdk/api/users/dto/UsersUserFull;", "(ZLcom/vk/dto/common/id/UserId;Lcom/vk/sdk/api/users/dto/UsersUserFull;)V", "()Z", "getUser", "()Lcom/vk/sdk/api/users/dto/UsersUserFull;", "getUserId", "()Lcom/vk/dto/common/id/UserId;", "component1", "component2", "component3", "copy", "equals", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesViewersItem {

    @SerializedName("is_liked")
    private final boolean isLiked;

    @SerializedName("user")
    private final UsersUserFull user;

    @SerializedName("user_id")
    private final UserId userId;

    public static /* synthetic */ StoriesViewersItem copy$default(StoriesViewersItem storiesViewersItem, boolean z, UserId userId, UsersUserFull usersUserFull, int i, Object obj) {
        if ((i & 1) != 0) {
            z = storiesViewersItem.isLiked;
        }
        if ((i & 2) != 0) {
            userId = storiesViewersItem.userId;
        }
        if ((i & 4) != 0) {
            usersUserFull = storiesViewersItem.user;
        }
        return storiesViewersItem.copy(z, userId, usersUserFull);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final boolean getIsLiked() {
        return this.isLiked;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final UsersUserFull getUser() {
        return this.user;
    }

    public final StoriesViewersItem copy(boolean isLiked, UserId userId, UsersUserFull user) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        return new StoriesViewersItem(isLiked, userId, user);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesViewersItem)) {
            return false;
        }
        StoriesViewersItem storiesViewersItem = (StoriesViewersItem) other;
        return this.isLiked == storiesViewersItem.isLiked && Intrinsics.areEqual(this.userId, storiesViewersItem.userId) && Intrinsics.areEqual(this.user, storiesViewersItem.user);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v1, types: [int] */
    /* JADX WARN: Type inference failed for: r0v6 */
    /* JADX WARN: Type inference failed for: r0v7 */
    public int hashCode() {
        boolean z = this.isLiked;
        ?? r0 = z;
        if (z) {
            r0 = 1;
        }
        int iHashCode = ((r0 * 31) + this.userId.hashCode()) * 31;
        UsersUserFull usersUserFull = this.user;
        return iHashCode + (usersUserFull == null ? 0 : usersUserFull.hashCode());
    }

    public String toString() {
        return "StoriesViewersItem(isLiked=" + this.isLiked + ", userId=" + this.userId + ", user=" + this.user + ')';
    }

    public StoriesViewersItem(boolean z, UserId userId, UsersUserFull usersUserFull) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        this.isLiked = z;
        this.userId = userId;
        this.user = usersUserFull;
    }

    public /* synthetic */ StoriesViewersItem(boolean z, UserId userId, UsersUserFull usersUserFull, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(z, userId, (i & 4) != 0 ? null : usersUserFull);
    }

    public final boolean isLiked() {
        return this.isLiked;
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final UsersUserFull getUser() {
        return this.user;
    }
}
