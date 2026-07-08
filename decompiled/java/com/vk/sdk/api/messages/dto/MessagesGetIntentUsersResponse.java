package com.vk.sdk.api.messages.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.users.dto.UsersUserFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesGetIntentUsersResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B'\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007¢\u0006\u0002\u0010\tJ\t\u0010\u0010\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0011\u001a\u00020\u0005HÆ\u0003J\u0011\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0003J/\u0010\u0013\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0014\u001a\u00020\u00152\b\u0010\u0016\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0019HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u001e\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000f¨\u0006\u001a"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGetIntentUsersResponse;", "", "count", "", FirebaseAnalytics.Param.ITEMS, "Lcom/vk/dto/common/id/UserId;", "profiles", "", "Lcom/vk/sdk/api/users/dto/UsersUserFull;", "(ILcom/vk/dto/common/id/UserId;Ljava/util/List;)V", "getCount", "()I", "getItems", "()Lcom/vk/dto/common/id/UserId;", "getProfiles", "()Ljava/util/List;", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesGetIntentUsersResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final UserId items;

    @SerializedName("profiles")
    private final List<UsersUserFull> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesGetIntentUsersResponse copy$default(MessagesGetIntentUsersResponse messagesGetIntentUsersResponse, int i, UserId userId, List list, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = messagesGetIntentUsersResponse.count;
        }
        if ((i2 & 2) != 0) {
            userId = messagesGetIntentUsersResponse.items;
        }
        if ((i2 & 4) != 0) {
            list = messagesGetIntentUsersResponse.profiles;
        }
        return messagesGetIntentUsersResponse.copy(i, userId, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getItems() {
        return this.items;
    }

    public final List<UsersUserFull> component3() {
        return this.profiles;
    }

    public final MessagesGetIntentUsersResponse copy(int count, UserId items, List<UsersUserFull> profiles) {
        Intrinsics.checkNotNullParameter(items, "items");
        return new MessagesGetIntentUsersResponse(count, items, profiles);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesGetIntentUsersResponse)) {
            return false;
        }
        MessagesGetIntentUsersResponse messagesGetIntentUsersResponse = (MessagesGetIntentUsersResponse) other;
        return this.count == messagesGetIntentUsersResponse.count && Intrinsics.areEqual(this.items, messagesGetIntentUsersResponse.items) && Intrinsics.areEqual(this.profiles, messagesGetIntentUsersResponse.profiles);
    }

    public int hashCode() {
        int iHashCode = ((this.count * 31) + this.items.hashCode()) * 31;
        List<UsersUserFull> list = this.profiles;
        return iHashCode + (list == null ? 0 : list.hashCode());
    }

    public String toString() {
        return "MessagesGetIntentUsersResponse(count=" + this.count + ", items=" + this.items + ", profiles=" + this.profiles + ')';
    }

    public MessagesGetIntentUsersResponse(int i, UserId items, List<UsersUserFull> list) {
        Intrinsics.checkNotNullParameter(items, "items");
        this.count = i;
        this.items = items;
        this.profiles = list;
    }

    public /* synthetic */ MessagesGetIntentUsersResponse(int i, UserId userId, List list, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, userId, (i2 & 4) != 0 ? null : list);
    }

    public final int getCount() {
        return this.count;
    }

    public final UserId getItems() {
        return this.items;
    }

    public final List<UsersUserFull> getProfiles() {
        return this.profiles;
    }
}
