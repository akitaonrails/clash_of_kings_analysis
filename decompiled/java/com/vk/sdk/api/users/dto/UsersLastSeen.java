package com.vk.sdk.api.users.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: compiled from: UsersLastSeen.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0005J\u0010\u0010\n\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0007J\u0010\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0007J&\u0010\f\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\rJ\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\b\u001a\u0004\b\u0006\u0010\u0007R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\b\u001a\u0004\b\t\u0010\u0007¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersLastSeen;", "", "platform", "", RtspHeaders.Values.TIME, "(Ljava/lang/Integer;Ljava/lang/Integer;)V", "getPlatform", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getTime", "component1", "component2", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/users/dto/UsersLastSeen;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersLastSeen {

    @SerializedName("platform")
    private final Integer platform;

    @SerializedName(RtspHeaders.Values.TIME)
    private final Integer time;

    /* JADX WARN: Multi-variable type inference failed */
    public UsersLastSeen() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ UsersLastSeen copy$default(UsersLastSeen usersLastSeen, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = usersLastSeen.platform;
        }
        if ((i & 2) != 0) {
            num2 = usersLastSeen.time;
        }
        return usersLastSeen.copy(num, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getPlatform() {
        return this.platform;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getTime() {
        return this.time;
    }

    public final UsersLastSeen copy(Integer platform, Integer time) {
        return new UsersLastSeen(platform, time);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersLastSeen)) {
            return false;
        }
        UsersLastSeen usersLastSeen = (UsersLastSeen) other;
        return Intrinsics.areEqual(this.platform, usersLastSeen.platform) && Intrinsics.areEqual(this.time, usersLastSeen.time);
    }

    public int hashCode() {
        Integer num = this.platform;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.time;
        return iHashCode + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "UsersLastSeen(platform=" + this.platform + ", time=" + this.time + ')';
    }

    public UsersLastSeen(Integer num, Integer num2) {
        this.platform = num;
        this.time = num2;
    }

    public /* synthetic */ UsersLastSeen(Integer num, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2);
    }

    public final Integer getPlatform() {
        return this.platform;
    }

    public final Integer getTime() {
        return this.time;
    }
}
