package com.vk.sdk.api.wall.dto;

import com.facebook.share.internal.ShareConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseLikesInfo;
import com.vk.sdk.api.comment.dto.CommentThread;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallWallComment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000H\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b1\b\u0086\b\u0018\u00002\u00020\u0001Bµ\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0016\u0012\u0010\b\u0002\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\t\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019¢\u0006\u0002\u0010\u001aJ\t\u00105\u001a\u00020\u0003HÆ\u0003J\u0010\u00106\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010,J\u000b\u00107\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u0010\u00108\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010,J\u000b\u00109\u001a\u0004\u0018\u00010\u0016HÆ\u0003J\u0011\u0010:\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\tHÆ\u0003J\u0010\u0010;\u001a\u0004\u0018\u00010\u0019HÆ\u0003¢\u0006\u0002\u0010 J\t\u0010<\u001a\u00020\u0003HÆ\u0003J\t\u0010=\u001a\u00020\u0003HÆ\u0003J\t\u0010>\u001a\u00020\u0007HÆ\u0003J\u0011\u0010?\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0003J\u000b\u0010@\u001a\u0004\u0018\u00010\fHÆ\u0003J\u000b\u0010A\u001a\u0004\u0018\u00010\u000eHÆ\u0003J\u0010\u0010B\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010,J\u0010\u0010C\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010,JÆ\u0001\u0010D\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00072\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00162\u0010\b\u0002\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\t2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0019HÆ\u0001¢\u0006\u0002\u0010EJ\u0013\u0010F\u001a\u00020\u00192\b\u0010G\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010H\u001a\u00020\u0003HÖ\u0001J\t\u0010I\u001a\u00020\u0007HÖ\u0001R\u001e\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u001cR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010!\u001a\u0004\b\u001f\u0010 R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010\u001eR\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010\u001eR\u0018\u0010\r\u001a\u0004\u0018\u00010\u000e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010'R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010)R\u001e\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010\u001cR\u001a\u0010\u0014\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010-\u001a\u0004\b+\u0010,R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010-\u001a\u0004\b.\u0010,R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010-\u001a\u0004\b/\u0010,R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010-\u001a\u0004\b0\u0010,R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u00102R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104¨\u0006J"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallWallComment;", "", "date", "", "fromId", "id", "text", "", "attachments", "", "Lcom/vk/sdk/api/wall/dto/WallCommentAttachment;", "donut", "Lcom/vk/sdk/api/wall/dto/WallWallCommentDonut;", "likes", "Lcom/vk/sdk/api/base/dto/BaseLikesInfo;", "realOffset", "replyToComment", "replyToUser", "thread", "Lcom/vk/sdk/api/comment/dto/CommentThread;", ShareConstants.RESULT_POST_ID, "ownerId", "Lcom/vk/dto/common/id/UserId;", "parentsStack", "deleted", "", "(IIILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/wall/dto/WallWallCommentDonut;Lcom/vk/sdk/api/base/dto/BaseLikesInfo;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/comment/dto/CommentThread;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/Boolean;)V", "getAttachments", "()Ljava/util/List;", "getDate", "()I", "getDeleted", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getDonut", "()Lcom/vk/sdk/api/wall/dto/WallWallCommentDonut;", "getFromId", "getId", "getLikes", "()Lcom/vk/sdk/api/base/dto/BaseLikesInfo;", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getParentsStack", "getPostId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getRealOffset", "getReplyToComment", "getReplyToUser", "getText", "()Ljava/lang/String;", "getThread", "()Lcom/vk/sdk/api/comment/dto/CommentThread;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IIILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/wall/dto/WallWallCommentDonut;Lcom/vk/sdk/api/base/dto/BaseLikesInfo;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/comment/dto/CommentThread;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/Boolean;)Lcom/vk/sdk/api/wall/dto/WallWallComment;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallWallComment {

    @SerializedName("attachments")
    private final List<WallCommentAttachment> attachments;

    @SerializedName("date")
    private final int date;

    @SerializedName("deleted")
    private final Boolean deleted;

    @SerializedName("donut")
    private final WallWallCommentDonut donut;

    @SerializedName("from_id")
    private final int fromId;

    @SerializedName("id")
    private final int id;

    @SerializedName("likes")
    private final BaseLikesInfo likes;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("parents_stack")
    private final List<Integer> parentsStack;

    @SerializedName(ShareConstants.WEB_DIALOG_RESULT_PARAM_POST_ID)
    private final Integer postId;

    @SerializedName("real_offset")
    private final Integer realOffset;

    @SerializedName("reply_to_comment")
    private final Integer replyToComment;

    @SerializedName("reply_to_user")
    private final Integer replyToUser;

    @SerializedName("text")
    private final String text;

    @SerializedName("thread")
    private final CommentThread thread;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getReplyToUser() {
        return this.replyToUser;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final CommentThread getThread() {
        return this.thread;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getPostId() {
        return this.postId;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final List<Integer> component14() {
        return this.parentsStack;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Boolean getDeleted() {
        return this.deleted;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getFromId() {
        return this.fromId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getText() {
        return this.text;
    }

    public final List<WallCommentAttachment> component5() {
        return this.attachments;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final WallWallCommentDonut getDonut() {
        return this.donut;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseLikesInfo getLikes() {
        return this.likes;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getRealOffset() {
        return this.realOffset;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getReplyToComment() {
        return this.replyToComment;
    }

    public final WallWallComment copy(int date, int fromId, int id, String text, List<WallCommentAttachment> attachments, WallWallCommentDonut donut, BaseLikesInfo likes, Integer realOffset, Integer replyToComment, Integer replyToUser, CommentThread thread, Integer postId, UserId ownerId, List<Integer> parentsStack, Boolean deleted) {
        Intrinsics.checkNotNullParameter(text, "text");
        return new WallWallComment(date, fromId, id, text, attachments, donut, likes, realOffset, replyToComment, replyToUser, thread, postId, ownerId, parentsStack, deleted);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallWallComment)) {
            return false;
        }
        WallWallComment wallWallComment = (WallWallComment) other;
        return this.date == wallWallComment.date && this.fromId == wallWallComment.fromId && this.id == wallWallComment.id && Intrinsics.areEqual(this.text, wallWallComment.text) && Intrinsics.areEqual(this.attachments, wallWallComment.attachments) && Intrinsics.areEqual(this.donut, wallWallComment.donut) && Intrinsics.areEqual(this.likes, wallWallComment.likes) && Intrinsics.areEqual(this.realOffset, wallWallComment.realOffset) && Intrinsics.areEqual(this.replyToComment, wallWallComment.replyToComment) && Intrinsics.areEqual(this.replyToUser, wallWallComment.replyToUser) && Intrinsics.areEqual(this.thread, wallWallComment.thread) && Intrinsics.areEqual(this.postId, wallWallComment.postId) && Intrinsics.areEqual(this.ownerId, wallWallComment.ownerId) && Intrinsics.areEqual(this.parentsStack, wallWallComment.parentsStack) && Intrinsics.areEqual(this.deleted, wallWallComment.deleted);
    }

    public int hashCode() {
        int iHashCode = ((((((this.date * 31) + this.fromId) * 31) + this.id) * 31) + this.text.hashCode()) * 31;
        List<WallCommentAttachment> list = this.attachments;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        WallWallCommentDonut wallWallCommentDonut = this.donut;
        int iHashCode3 = (iHashCode2 + (wallWallCommentDonut == null ? 0 : wallWallCommentDonut.hashCode())) * 31;
        BaseLikesInfo baseLikesInfo = this.likes;
        int iHashCode4 = (iHashCode3 + (baseLikesInfo == null ? 0 : baseLikesInfo.hashCode())) * 31;
        Integer num = this.realOffset;
        int iHashCode5 = (iHashCode4 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.replyToComment;
        int iHashCode6 = (iHashCode5 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.replyToUser;
        int iHashCode7 = (iHashCode6 + (num3 == null ? 0 : num3.hashCode())) * 31;
        CommentThread commentThread = this.thread;
        int iHashCode8 = (iHashCode7 + (commentThread == null ? 0 : commentThread.hashCode())) * 31;
        Integer num4 = this.postId;
        int iHashCode9 = (iHashCode8 + (num4 == null ? 0 : num4.hashCode())) * 31;
        UserId userId = this.ownerId;
        int iHashCode10 = (iHashCode9 + (userId == null ? 0 : userId.hashCode())) * 31;
        List<Integer> list2 = this.parentsStack;
        int iHashCode11 = (iHashCode10 + (list2 == null ? 0 : list2.hashCode())) * 31;
        Boolean bool = this.deleted;
        return iHashCode11 + (bool != null ? bool.hashCode() : 0);
    }

    public String toString() {
        return "WallWallComment(date=" + this.date + ", fromId=" + this.fromId + ", id=" + this.id + ", text=" + this.text + ", attachments=" + this.attachments + ", donut=" + this.donut + ", likes=" + this.likes + ", realOffset=" + this.realOffset + ", replyToComment=" + this.replyToComment + ", replyToUser=" + this.replyToUser + ", thread=" + this.thread + ", postId=" + this.postId + ", ownerId=" + this.ownerId + ", parentsStack=" + this.parentsStack + ", deleted=" + this.deleted + ')';
    }

    public WallWallComment(int i, int i2, int i3, String text, List<WallCommentAttachment> list, WallWallCommentDonut wallWallCommentDonut, BaseLikesInfo baseLikesInfo, Integer num, Integer num2, Integer num3, CommentThread commentThread, Integer num4, UserId userId, List<Integer> list2, Boolean bool) {
        Intrinsics.checkNotNullParameter(text, "text");
        this.date = i;
        this.fromId = i2;
        this.id = i3;
        this.text = text;
        this.attachments = list;
        this.donut = wallWallCommentDonut;
        this.likes = baseLikesInfo;
        this.realOffset = num;
        this.replyToComment = num2;
        this.replyToUser = num3;
        this.thread = commentThread;
        this.postId = num4;
        this.ownerId = userId;
        this.parentsStack = list2;
        this.deleted = bool;
    }

    public /* synthetic */ WallWallComment(int i, int i2, int i3, String str, List list, WallWallCommentDonut wallWallCommentDonut, BaseLikesInfo baseLikesInfo, Integer num, Integer num2, Integer num3, CommentThread commentThread, Integer num4, UserId userId, List list2, Boolean bool, int i4, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, i3, str, (i4 & 16) != 0 ? null : list, (i4 & 32) != 0 ? null : wallWallCommentDonut, (i4 & 64) != 0 ? null : baseLikesInfo, (i4 & 128) != 0 ? null : num, (i4 & 256) != 0 ? null : num2, (i4 & 512) != 0 ? null : num3, (i4 & 1024) != 0 ? null : commentThread, (i4 & 2048) != 0 ? null : num4, (i4 & 4096) != 0 ? null : userId, (i4 & 8192) != 0 ? null : list2, (i4 & 16384) != 0 ? null : bool);
    }

    public final int getDate() {
        return this.date;
    }

    public final int getFromId() {
        return this.fromId;
    }

    public final int getId() {
        return this.id;
    }

    public final String getText() {
        return this.text;
    }

    public final List<WallCommentAttachment> getAttachments() {
        return this.attachments;
    }

    public final WallWallCommentDonut getDonut() {
        return this.donut;
    }

    public final BaseLikesInfo getLikes() {
        return this.likes;
    }

    public final Integer getRealOffset() {
        return this.realOffset;
    }

    public final Integer getReplyToComment() {
        return this.replyToComment;
    }

    public final Integer getReplyToUser() {
        return this.replyToUser;
    }

    public final CommentThread getThread() {
        return this.thread;
    }

    public final Integer getPostId() {
        return this.postId;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final List<Integer> getParentsStack() {
        return this.parentsStack;
    }

    public final Boolean getDeleted() {
        return this.deleted;
    }
}
