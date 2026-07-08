package com.vk.sdk.api.comment.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.wall.dto.WallWallComment;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: CommentThread.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0016\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BC\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\b\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u000bJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJ\u0011\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\bHÆ\u0003J\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJN\u0010\u001a\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00052\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\b2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u00052\b\u0010\u001d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001e\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001f\u001a\u00020 HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0011\u0010\rR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0014\u0010\r¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/comment/dto/CommentThread;", "", "count", "", "canPost", "", "groupsCanPost", FirebaseAnalytics.Param.ITEMS, "", "Lcom/vk/sdk/api/wall/dto/WallWallComment;", "showReplyButton", "(ILjava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/Boolean;)V", "getCanPost", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getCount", "()I", "getGroupsCanPost", "getItems", "()Ljava/util/List;", "getShowReplyButton", "component1", "component2", "component3", "component4", "component5", "copy", "(ILjava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/Boolean;)Lcom/vk/sdk/api/comment/dto/CommentThread;", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class CommentThread {

    @SerializedName("can_post")
    private final Boolean canPost;

    @SerializedName("count")
    private final int count;

    @SerializedName("groups_can_post")
    private final Boolean groupsCanPost;

    @SerializedName(FirebaseAnalytics.Param.ITEMS)
    private final List<WallWallComment> items;

    @SerializedName("show_reply_button")
    private final Boolean showReplyButton;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ CommentThread copy$default(CommentThread commentThread, int i, Boolean bool, Boolean bool2, List list, Boolean bool3, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = commentThread.count;
        }
        if ((i2 & 2) != 0) {
            bool = commentThread.canPost;
        }
        Boolean bool4 = bool;
        if ((i2 & 4) != 0) {
            bool2 = commentThread.groupsCanPost;
        }
        Boolean bool5 = bool2;
        if ((i2 & 8) != 0) {
            list = commentThread.items;
        }
        List list2 = list;
        if ((i2 & 16) != 0) {
            bool3 = commentThread.showReplyButton;
        }
        return commentThread.copy(i, bool4, bool5, list2, bool3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Boolean getCanPost() {
        return this.canPost;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    public final List<WallWallComment> component4() {
        return this.items;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Boolean getShowReplyButton() {
        return this.showReplyButton;
    }

    public final CommentThread copy(int count, Boolean canPost, Boolean groupsCanPost, List<WallWallComment> items, Boolean showReplyButton) {
        return new CommentThread(count, canPost, groupsCanPost, items, showReplyButton);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof CommentThread)) {
            return false;
        }
        CommentThread commentThread = (CommentThread) other;
        return this.count == commentThread.count && Intrinsics.areEqual(this.canPost, commentThread.canPost) && Intrinsics.areEqual(this.groupsCanPost, commentThread.groupsCanPost) && Intrinsics.areEqual(this.items, commentThread.items) && Intrinsics.areEqual(this.showReplyButton, commentThread.showReplyButton);
    }

    public int hashCode() {
        int i = this.count * 31;
        Boolean bool = this.canPost;
        int iHashCode = (i + (bool == null ? 0 : bool.hashCode())) * 31;
        Boolean bool2 = this.groupsCanPost;
        int iHashCode2 = (iHashCode + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        List<WallWallComment> list = this.items;
        int iHashCode3 = (iHashCode2 + (list == null ? 0 : list.hashCode())) * 31;
        Boolean bool3 = this.showReplyButton;
        return iHashCode3 + (bool3 != null ? bool3.hashCode() : 0);
    }

    public String toString() {
        return "CommentThread(count=" + this.count + ", canPost=" + this.canPost + ", groupsCanPost=" + this.groupsCanPost + ", items=" + this.items + ", showReplyButton=" + this.showReplyButton + ')';
    }

    public CommentThread(int i, Boolean bool, Boolean bool2, List<WallWallComment> list, Boolean bool3) {
        this.count = i;
        this.canPost = bool;
        this.groupsCanPost = bool2;
        this.items = list;
        this.showReplyButton = bool3;
    }

    public /* synthetic */ CommentThread(int i, Boolean bool, Boolean bool2, List list, Boolean bool3, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : bool, (i2 & 4) != 0 ? null : bool2, (i2 & 8) != 0 ? null : list, (i2 & 16) != 0 ? null : bool3);
    }

    public final int getCount() {
        return this.count;
    }

    public final Boolean getCanPost() {
        return this.canPost;
    }

    public final Boolean getGroupsCanPost() {
        return this.groupsCanPost;
    }

    public final List<WallWallComment> getItems() {
        return this.items;
    }

    public final Boolean getShowReplyButton() {
        return this.showReplyButton;
    }
}
