package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsSettingsTwitter.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0003\b\u0086\b\u0018\u00002\u00020\u0001:\u0001\u0014B\u0019\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u001f\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter;", "", "status", "Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter$Status;", "name", "", "(Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter$Status;Ljava/lang/String;)V", "getName", "()Ljava/lang/String;", "getStatus", "()Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter$Status;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "Status", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsSettingsTwitter {

    @SerializedName("name")
    private final String name;

    @SerializedName("status")
    private final Status status;

    public static /* synthetic */ GroupsSettingsTwitter copy$default(GroupsSettingsTwitter groupsSettingsTwitter, Status status, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            status = groupsSettingsTwitter.status;
        }
        if ((i & 2) != 0) {
            str = groupsSettingsTwitter.name;
        }
        return groupsSettingsTwitter.copy(status, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Status getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getName() {
        return this.name;
    }

    public final GroupsSettingsTwitter copy(Status status, String name) {
        Intrinsics.checkNotNullParameter(status, "status");
        return new GroupsSettingsTwitter(status, name);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsSettingsTwitter)) {
            return false;
        }
        GroupsSettingsTwitter groupsSettingsTwitter = (GroupsSettingsTwitter) other;
        return this.status == groupsSettingsTwitter.status && Intrinsics.areEqual(this.name, groupsSettingsTwitter.name);
    }

    public int hashCode() {
        int iHashCode = this.status.hashCode() * 31;
        String str = this.name;
        return iHashCode + (str == null ? 0 : str.hashCode());
    }

    public String toString() {
        return "GroupsSettingsTwitter(status=" + this.status + ", name=" + this.name + ')';
    }

    public GroupsSettingsTwitter(Status status, String str) {
        Intrinsics.checkNotNullParameter(status, "status");
        this.status = status;
        this.name = str;
    }

    public /* synthetic */ GroupsSettingsTwitter(Status status, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(status, (i & 2) != 0 ? null : str);
    }

    public final Status getStatus() {
        return this.status;
    }

    public final String getName() {
        return this.name;
    }

    /* JADX INFO: compiled from: GroupsSettingsTwitter.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\b¨\u0006\t"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter$Status;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "LOADING", "SYNC", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Status {
        LOADING("loading"),
        SYNC("sync");

        private final String value;

        Status(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
