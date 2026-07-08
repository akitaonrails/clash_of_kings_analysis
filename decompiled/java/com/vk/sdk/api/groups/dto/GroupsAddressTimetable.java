package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsAddressTimetable.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0018\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BY\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\nJ\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0003J]\u0010\u001a\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\u001b\u001a\u00020\u001c2\b\u0010\u001d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001e\u001a\u00020\u001fHÖ\u0001J\t\u0010 \u001a\u00020!HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\fR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\fR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\fR\u0018\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\fR\u0018\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\f¨\u0006\""}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetable;", "", "fri", "Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;", "mon", "sat", "sun", "thu", "tue", "wed", "(Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;)V", "getFri", "()Lcom/vk/sdk/api/groups/dto/GroupsAddressTimetableDay;", "getMon", "getSat", "getSun", "getThu", "getTue", "getWed", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsAddressTimetable {

    @SerializedName("fri")
    private final GroupsAddressTimetableDay fri;

    @SerializedName("mon")
    private final GroupsAddressTimetableDay mon;

    @SerializedName("sat")
    private final GroupsAddressTimetableDay sat;

    @SerializedName("sun")
    private final GroupsAddressTimetableDay sun;

    @SerializedName("thu")
    private final GroupsAddressTimetableDay thu;

    @SerializedName("tue")
    private final GroupsAddressTimetableDay tue;

    @SerializedName("wed")
    private final GroupsAddressTimetableDay wed;

    public GroupsAddressTimetable() {
        this(null, null, null, null, null, null, null, 127, null);
    }

    public static /* synthetic */ GroupsAddressTimetable copy$default(GroupsAddressTimetable groupsAddressTimetable, GroupsAddressTimetableDay groupsAddressTimetableDay, GroupsAddressTimetableDay groupsAddressTimetableDay2, GroupsAddressTimetableDay groupsAddressTimetableDay3, GroupsAddressTimetableDay groupsAddressTimetableDay4, GroupsAddressTimetableDay groupsAddressTimetableDay5, GroupsAddressTimetableDay groupsAddressTimetableDay6, GroupsAddressTimetableDay groupsAddressTimetableDay7, int i, Object obj) {
        if ((i & 1) != 0) {
            groupsAddressTimetableDay = groupsAddressTimetable.fri;
        }
        if ((i & 2) != 0) {
            groupsAddressTimetableDay2 = groupsAddressTimetable.mon;
        }
        GroupsAddressTimetableDay groupsAddressTimetableDay8 = groupsAddressTimetableDay2;
        if ((i & 4) != 0) {
            groupsAddressTimetableDay3 = groupsAddressTimetable.sat;
        }
        GroupsAddressTimetableDay groupsAddressTimetableDay9 = groupsAddressTimetableDay3;
        if ((i & 8) != 0) {
            groupsAddressTimetableDay4 = groupsAddressTimetable.sun;
        }
        GroupsAddressTimetableDay groupsAddressTimetableDay10 = groupsAddressTimetableDay4;
        if ((i & 16) != 0) {
            groupsAddressTimetableDay5 = groupsAddressTimetable.thu;
        }
        GroupsAddressTimetableDay groupsAddressTimetableDay11 = groupsAddressTimetableDay5;
        if ((i & 32) != 0) {
            groupsAddressTimetableDay6 = groupsAddressTimetable.tue;
        }
        GroupsAddressTimetableDay groupsAddressTimetableDay12 = groupsAddressTimetableDay6;
        if ((i & 64) != 0) {
            groupsAddressTimetableDay7 = groupsAddressTimetable.wed;
        }
        return groupsAddressTimetable.copy(groupsAddressTimetableDay, groupsAddressTimetableDay8, groupsAddressTimetableDay9, groupsAddressTimetableDay10, groupsAddressTimetableDay11, groupsAddressTimetableDay12, groupsAddressTimetableDay7);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final GroupsAddressTimetableDay getFri() {
        return this.fri;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final GroupsAddressTimetableDay getMon() {
        return this.mon;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final GroupsAddressTimetableDay getSat() {
        return this.sat;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final GroupsAddressTimetableDay getSun() {
        return this.sun;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final GroupsAddressTimetableDay getThu() {
        return this.thu;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final GroupsAddressTimetableDay getTue() {
        return this.tue;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final GroupsAddressTimetableDay getWed() {
        return this.wed;
    }

    public final GroupsAddressTimetable copy(GroupsAddressTimetableDay fri, GroupsAddressTimetableDay mon, GroupsAddressTimetableDay sat, GroupsAddressTimetableDay sun, GroupsAddressTimetableDay thu, GroupsAddressTimetableDay tue, GroupsAddressTimetableDay wed) {
        return new GroupsAddressTimetable(fri, mon, sat, sun, thu, tue, wed);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsAddressTimetable)) {
            return false;
        }
        GroupsAddressTimetable groupsAddressTimetable = (GroupsAddressTimetable) other;
        return Intrinsics.areEqual(this.fri, groupsAddressTimetable.fri) && Intrinsics.areEqual(this.mon, groupsAddressTimetable.mon) && Intrinsics.areEqual(this.sat, groupsAddressTimetable.sat) && Intrinsics.areEqual(this.sun, groupsAddressTimetable.sun) && Intrinsics.areEqual(this.thu, groupsAddressTimetable.thu) && Intrinsics.areEqual(this.tue, groupsAddressTimetable.tue) && Intrinsics.areEqual(this.wed, groupsAddressTimetable.wed);
    }

    public int hashCode() {
        GroupsAddressTimetableDay groupsAddressTimetableDay = this.fri;
        int iHashCode = (groupsAddressTimetableDay == null ? 0 : groupsAddressTimetableDay.hashCode()) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay2 = this.mon;
        int iHashCode2 = (iHashCode + (groupsAddressTimetableDay2 == null ? 0 : groupsAddressTimetableDay2.hashCode())) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay3 = this.sat;
        int iHashCode3 = (iHashCode2 + (groupsAddressTimetableDay3 == null ? 0 : groupsAddressTimetableDay3.hashCode())) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay4 = this.sun;
        int iHashCode4 = (iHashCode3 + (groupsAddressTimetableDay4 == null ? 0 : groupsAddressTimetableDay4.hashCode())) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay5 = this.thu;
        int iHashCode5 = (iHashCode4 + (groupsAddressTimetableDay5 == null ? 0 : groupsAddressTimetableDay5.hashCode())) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay6 = this.tue;
        int iHashCode6 = (iHashCode5 + (groupsAddressTimetableDay6 == null ? 0 : groupsAddressTimetableDay6.hashCode())) * 31;
        GroupsAddressTimetableDay groupsAddressTimetableDay7 = this.wed;
        return iHashCode6 + (groupsAddressTimetableDay7 != null ? groupsAddressTimetableDay7.hashCode() : 0);
    }

    public String toString() {
        return "GroupsAddressTimetable(fri=" + this.fri + ", mon=" + this.mon + ", sat=" + this.sat + ", sun=" + this.sun + ", thu=" + this.thu + ", tue=" + this.tue + ", wed=" + this.wed + ')';
    }

    public GroupsAddressTimetable(GroupsAddressTimetableDay groupsAddressTimetableDay, GroupsAddressTimetableDay groupsAddressTimetableDay2, GroupsAddressTimetableDay groupsAddressTimetableDay3, GroupsAddressTimetableDay groupsAddressTimetableDay4, GroupsAddressTimetableDay groupsAddressTimetableDay5, GroupsAddressTimetableDay groupsAddressTimetableDay6, GroupsAddressTimetableDay groupsAddressTimetableDay7) {
        this.fri = groupsAddressTimetableDay;
        this.mon = groupsAddressTimetableDay2;
        this.sat = groupsAddressTimetableDay3;
        this.sun = groupsAddressTimetableDay4;
        this.thu = groupsAddressTimetableDay5;
        this.tue = groupsAddressTimetableDay6;
        this.wed = groupsAddressTimetableDay7;
    }

    public /* synthetic */ GroupsAddressTimetable(GroupsAddressTimetableDay groupsAddressTimetableDay, GroupsAddressTimetableDay groupsAddressTimetableDay2, GroupsAddressTimetableDay groupsAddressTimetableDay3, GroupsAddressTimetableDay groupsAddressTimetableDay4, GroupsAddressTimetableDay groupsAddressTimetableDay5, GroupsAddressTimetableDay groupsAddressTimetableDay6, GroupsAddressTimetableDay groupsAddressTimetableDay7, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : groupsAddressTimetableDay, (i & 2) != 0 ? null : groupsAddressTimetableDay2, (i & 4) != 0 ? null : groupsAddressTimetableDay3, (i & 8) != 0 ? null : groupsAddressTimetableDay4, (i & 16) != 0 ? null : groupsAddressTimetableDay5, (i & 32) != 0 ? null : groupsAddressTimetableDay6, (i & 64) != 0 ? null : groupsAddressTimetableDay7);
    }

    public final GroupsAddressTimetableDay getFri() {
        return this.fri;
    }

    public final GroupsAddressTimetableDay getMon() {
        return this.mon;
    }

    public final GroupsAddressTimetableDay getSat() {
        return this.sat;
    }

    public final GroupsAddressTimetableDay getSun() {
        return this.sun;
    }

    public final GroupsAddressTimetableDay getThu() {
        return this.thu;
    }

    public final GroupsAddressTimetableDay getTue() {
        return this.tue;
    }

    public final GroupsAddressTimetableDay getWed() {
        return this.wed;
    }
}
