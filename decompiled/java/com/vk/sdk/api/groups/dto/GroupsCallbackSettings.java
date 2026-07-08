package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsCallbackSettings.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsCallbackSettings;", "", "apiVersion", "", "events", "Lcom/vk/sdk/api/groups/dto/GroupsLongPollEvents;", "(Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsLongPollEvents;)V", "getApiVersion", "()Ljava/lang/String;", "getEvents", "()Lcom/vk/sdk/api/groups/dto/GroupsLongPollEvents;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsCallbackSettings {

    @SerializedName("api_version")
    private final String apiVersion;

    @SerializedName("events")
    private final GroupsLongPollEvents events;

    /* JADX WARN: Multi-variable type inference failed */
    public GroupsCallbackSettings() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ GroupsCallbackSettings copy$default(GroupsCallbackSettings groupsCallbackSettings, String str, GroupsLongPollEvents groupsLongPollEvents, int i, Object obj) {
        if ((i & 1) != 0) {
            str = groupsCallbackSettings.apiVersion;
        }
        if ((i & 2) != 0) {
            groupsLongPollEvents = groupsCallbackSettings.events;
        }
        return groupsCallbackSettings.copy(str, groupsLongPollEvents);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getApiVersion() {
        return this.apiVersion;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final GroupsLongPollEvents getEvents() {
        return this.events;
    }

    public final GroupsCallbackSettings copy(String apiVersion, GroupsLongPollEvents events) {
        return new GroupsCallbackSettings(apiVersion, events);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsCallbackSettings)) {
            return false;
        }
        GroupsCallbackSettings groupsCallbackSettings = (GroupsCallbackSettings) other;
        return Intrinsics.areEqual(this.apiVersion, groupsCallbackSettings.apiVersion) && Intrinsics.areEqual(this.events, groupsCallbackSettings.events);
    }

    public int hashCode() {
        String str = this.apiVersion;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        GroupsLongPollEvents groupsLongPollEvents = this.events;
        return iHashCode + (groupsLongPollEvents != null ? groupsLongPollEvents.hashCode() : 0);
    }

    public String toString() {
        return "GroupsCallbackSettings(apiVersion=" + this.apiVersion + ", events=" + this.events + ')';
    }

    public GroupsCallbackSettings(String str, GroupsLongPollEvents groupsLongPollEvents) {
        this.apiVersion = str;
        this.events = groupsLongPollEvents;
    }

    public /* synthetic */ GroupsCallbackSettings(String str, GroupsLongPollEvents groupsLongPollEvents, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : groupsLongPollEvents);
    }

    public final String getApiVersion() {
        return this.apiVersion;
    }

    public final GroupsLongPollEvents getEvents() {
        return this.events;
    }
}
