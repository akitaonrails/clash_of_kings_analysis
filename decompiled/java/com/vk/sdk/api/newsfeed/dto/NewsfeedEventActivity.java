package com.vk.sdk.api.newsfeed.dto;

import com.facebook.appevents.integrity.IntegrityManager;
import com.facebook.internal.NativeProtocol;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.groups.dto.GroupsGroupFullMemberStatus;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: compiled from: NewsfeedEventActivity.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0018\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BC\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\fJ\t\u0010\u0018\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J\t\u0010\u001a\u001a\u00020\bHÆ\u0003J\t\u0010\u001b\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u001c\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u001d\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0016JT\u0010\u001e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00052\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u001fJ\u0013\u0010 \u001a\u00020!2\b\u0010\"\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010#\u001a\u00020\u0006HÖ\u0001J\t\u0010$\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000eR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u000eR\u001a\u0010\u000b\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0017\u001a\u0004\b\u0015\u0010\u0016¨\u0006%"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedEventActivity;", "", "buttonText", "", NativeProtocol.AUDIENCE_FRIENDS, "", "", "memberStatus", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFullMemberStatus;", "text", IntegrityManager.INTEGRITY_TYPE_ADDRESS, RtspHeaders.Values.TIME, "(Ljava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullMemberStatus;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;)V", "getAddress", "()Ljava/lang/String;", "getButtonText", "getFriends", "()Ljava/util/List;", "getMemberStatus", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupFullMemberStatus;", "getText", "getTime", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(Ljava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullMemberStatus;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;)Lcom/vk/sdk/api/newsfeed/dto/NewsfeedEventActivity;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedEventActivity {

    @SerializedName(IntegrityManager.INTEGRITY_TYPE_ADDRESS)
    private final String address;

    @SerializedName("button_text")
    private final String buttonText;

    @SerializedName(NativeProtocol.AUDIENCE_FRIENDS)
    private final List<Integer> friends;

    @SerializedName("member_status")
    private final GroupsGroupFullMemberStatus memberStatus;

    @SerializedName("text")
    private final String text;

    @SerializedName(RtspHeaders.Values.TIME)
    private final Integer time;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ NewsfeedEventActivity copy$default(NewsfeedEventActivity newsfeedEventActivity, String str, List list, GroupsGroupFullMemberStatus groupsGroupFullMemberStatus, String str2, String str3, Integer num, int i, Object obj) {
        if ((i & 1) != 0) {
            str = newsfeedEventActivity.buttonText;
        }
        if ((i & 2) != 0) {
            list = newsfeedEventActivity.friends;
        }
        List list2 = list;
        if ((i & 4) != 0) {
            groupsGroupFullMemberStatus = newsfeedEventActivity.memberStatus;
        }
        GroupsGroupFullMemberStatus groupsGroupFullMemberStatus2 = groupsGroupFullMemberStatus;
        if ((i & 8) != 0) {
            str2 = newsfeedEventActivity.text;
        }
        String str4 = str2;
        if ((i & 16) != 0) {
            str3 = newsfeedEventActivity.address;
        }
        String str5 = str3;
        if ((i & 32) != 0) {
            num = newsfeedEventActivity.time;
        }
        return newsfeedEventActivity.copy(str, list2, groupsGroupFullMemberStatus2, str4, str5, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getButtonText() {
        return this.buttonText;
    }

    public final List<Integer> component2() {
        return this.friends;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final GroupsGroupFullMemberStatus getMemberStatus() {
        return this.memberStatus;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getText() {
        return this.text;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getAddress() {
        return this.address;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getTime() {
        return this.time;
    }

    public final NewsfeedEventActivity copy(String buttonText, List<Integer> friends, GroupsGroupFullMemberStatus memberStatus, String text, String address, Integer time) {
        Intrinsics.checkNotNullParameter(buttonText, "buttonText");
        Intrinsics.checkNotNullParameter(friends, "friends");
        Intrinsics.checkNotNullParameter(memberStatus, "memberStatus");
        Intrinsics.checkNotNullParameter(text, "text");
        return new NewsfeedEventActivity(buttonText, friends, memberStatus, text, address, time);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedEventActivity)) {
            return false;
        }
        NewsfeedEventActivity newsfeedEventActivity = (NewsfeedEventActivity) other;
        return Intrinsics.areEqual(this.buttonText, newsfeedEventActivity.buttonText) && Intrinsics.areEqual(this.friends, newsfeedEventActivity.friends) && this.memberStatus == newsfeedEventActivity.memberStatus && Intrinsics.areEqual(this.text, newsfeedEventActivity.text) && Intrinsics.areEqual(this.address, newsfeedEventActivity.address) && Intrinsics.areEqual(this.time, newsfeedEventActivity.time);
    }

    public int hashCode() {
        int iHashCode = ((((((this.buttonText.hashCode() * 31) + this.friends.hashCode()) * 31) + this.memberStatus.hashCode()) * 31) + this.text.hashCode()) * 31;
        String str = this.address;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.time;
        return iHashCode2 + (num != null ? num.hashCode() : 0);
    }

    public String toString() {
        return "NewsfeedEventActivity(buttonText=" + this.buttonText + ", friends=" + this.friends + ", memberStatus=" + this.memberStatus + ", text=" + this.text + ", address=" + this.address + ", time=" + this.time + ')';
    }

    public NewsfeedEventActivity(String buttonText, List<Integer> friends, GroupsGroupFullMemberStatus memberStatus, String text, String str, Integer num) {
        Intrinsics.checkNotNullParameter(buttonText, "buttonText");
        Intrinsics.checkNotNullParameter(friends, "friends");
        Intrinsics.checkNotNullParameter(memberStatus, "memberStatus");
        Intrinsics.checkNotNullParameter(text, "text");
        this.buttonText = buttonText;
        this.friends = friends;
        this.memberStatus = memberStatus;
        this.text = text;
        this.address = str;
        this.time = num;
    }

    public /* synthetic */ NewsfeedEventActivity(String str, List list, GroupsGroupFullMemberStatus groupsGroupFullMemberStatus, String str2, String str3, Integer num, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, list, groupsGroupFullMemberStatus, str2, (i & 16) != 0 ? null : str3, (i & 32) != 0 ? null : num);
    }

    public final String getButtonText() {
        return this.buttonText;
    }

    public final List<Integer> getFriends() {
        return this.friends;
    }

    public final GroupsGroupFullMemberStatus getMemberStatus() {
        return this.memberStatus;
    }

    public final String getText() {
        return this.text;
    }

    public final String getAddress() {
        return this.address;
    }

    public final Integer getTime() {
        return this.time;
    }
}
