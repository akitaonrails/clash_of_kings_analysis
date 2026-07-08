package com.vk.sdk.api.polls.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PollsFriend.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\t\u0010\u0007\u001a\u00020\u0003HÆ\u0003J\u0013\u0010\b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\f\u001a\u00020\rHÖ\u0001J\t\u0010\u000e\u001a\u00020\u000fHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u0010"}, d2 = {"Lcom/vk/sdk/api/polls/dto/PollsFriend;", "", "id", "Lcom/vk/dto/common/id/UserId;", "(Lcom/vk/dto/common/id/UserId;)V", "getId", "()Lcom/vk/dto/common/id/UserId;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PollsFriend {

    @SerializedName("id")
    private final UserId id;

    public static /* synthetic */ PollsFriend copy$default(PollsFriend pollsFriend, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = pollsFriend.id;
        }
        return pollsFriend.copy(userId);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getId() {
        return this.id;
    }

    public final PollsFriend copy(UserId id) {
        Intrinsics.checkNotNullParameter(id, "id");
        return new PollsFriend(id);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof PollsFriend) && Intrinsics.areEqual(this.id, ((PollsFriend) other).id);
    }

    public int hashCode() {
        return this.id.hashCode();
    }

    public String toString() {
        return "PollsFriend(id=" + this.id + ')';
    }

    public PollsFriend(UserId id) {
        Intrinsics.checkNotNullParameter(id, "id");
        this.id = id;
    }

    public final UserId getId() {
        return this.id;
    }
}
