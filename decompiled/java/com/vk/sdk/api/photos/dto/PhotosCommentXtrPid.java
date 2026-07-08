package com.vk.sdk.api.photos.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseLikesInfo;
import com.vk.sdk.api.comment.dto.CommentThread;
import com.vk.sdk.api.wall.dto.WallCommentAttachment;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosCommentXtrPid.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000:\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b!\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u0081\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\n\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010\u0013J\t\u0010&\u001a\u00020\u0003HÆ\u0003J\u0011\u0010'\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\nHÆ\u0003J\u000b\u0010(\u001a\u0004\u0018\u00010\u0012HÆ\u0003J\t\u0010)\u001a\u00020\u0003HÆ\u0003J\t\u0010*\u001a\u00020\u0003HÆ\u0003J\t\u0010+\u001a\u00020\u0003HÆ\u0003J\t\u0010,\u001a\u00020\bHÆ\u0003J\u0011\u0010-\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\nHÆ\u0003J\u000b\u0010.\u001a\u0004\u0018\u00010\rHÆ\u0003J\u0010\u0010/\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001fJ\u0010\u00100\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u001fJ\u0094\u0001\u00101\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\b2\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\n2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012HÆ\u0001¢\u0006\u0002\u00102J\u0013\u00103\u001a\u0002042\b\u00105\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00106\u001a\u00020\u0003HÖ\u0001J\t\u00107\u001a\u00020\bHÖ\u0001R\u001e\u0010\t\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0017R\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0017R\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u001e\u0010\u0010\u001a\n\u0012\u0004\u0012\u00020\u0003\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u0015R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u0017R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010 \u001a\u0004\b\u001e\u0010\u001fR\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010 \u001a\u0004\b!\u0010\u001fR\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010%¨\u00068"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosCommentXtrPid;", "", "date", "", "fromId", "id", "pid", "text", "", "attachments", "", "Lcom/vk/sdk/api/wall/dto/WallCommentAttachment;", "likes", "Lcom/vk/sdk/api/base/dto/BaseLikesInfo;", "replyToComment", "replyToUser", "parentsStack", "thread", "Lcom/vk/sdk/api/comment/dto/CommentThread;", "(IIIILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseLikesInfo;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/comment/dto/CommentThread;)V", "getAttachments", "()Ljava/util/List;", "getDate", "()I", "getFromId", "getId", "getLikes", "()Lcom/vk/sdk/api/base/dto/BaseLikesInfo;", "getParentsStack", "getPid", "getReplyToComment", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getReplyToUser", "getText", "()Ljava/lang/String;", "getThread", "()Lcom/vk/sdk/api/comment/dto/CommentThread;", "component1", "component10", "component11", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IIIILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseLikesInfo;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/comment/dto/CommentThread;)Lcom/vk/sdk/api/photos/dto/PhotosCommentXtrPid;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosCommentXtrPid {

    @SerializedName("attachments")
    private final List<WallCommentAttachment> attachments;

    @SerializedName("date")
    private final int date;

    @SerializedName("from_id")
    private final int fromId;

    @SerializedName("id")
    private final int id;

    @SerializedName("likes")
    private final BaseLikesInfo likes;

    @SerializedName("parents_stack")
    private final List<Integer> parentsStack;

    @SerializedName("pid")
    private final int pid;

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

    public final List<Integer> component10() {
        return this.parentsStack;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final CommentThread getThread() {
        return this.thread;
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
    public final int getPid() {
        return this.pid;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getText() {
        return this.text;
    }

    public final List<WallCommentAttachment> component6() {
        return this.attachments;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseLikesInfo getLikes() {
        return this.likes;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getReplyToComment() {
        return this.replyToComment;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getReplyToUser() {
        return this.replyToUser;
    }

    public final PhotosCommentXtrPid copy(int date, int fromId, int id, int pid, String text, List<WallCommentAttachment> attachments, BaseLikesInfo likes, Integer replyToComment, Integer replyToUser, List<Integer> parentsStack, CommentThread thread) {
        Intrinsics.checkNotNullParameter(text, "text");
        return new PhotosCommentXtrPid(date, fromId, id, pid, text, attachments, likes, replyToComment, replyToUser, parentsStack, thread);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosCommentXtrPid)) {
            return false;
        }
        PhotosCommentXtrPid photosCommentXtrPid = (PhotosCommentXtrPid) other;
        return this.date == photosCommentXtrPid.date && this.fromId == photosCommentXtrPid.fromId && this.id == photosCommentXtrPid.id && this.pid == photosCommentXtrPid.pid && Intrinsics.areEqual(this.text, photosCommentXtrPid.text) && Intrinsics.areEqual(this.attachments, photosCommentXtrPid.attachments) && Intrinsics.areEqual(this.likes, photosCommentXtrPid.likes) && Intrinsics.areEqual(this.replyToComment, photosCommentXtrPid.replyToComment) && Intrinsics.areEqual(this.replyToUser, photosCommentXtrPid.replyToUser) && Intrinsics.areEqual(this.parentsStack, photosCommentXtrPid.parentsStack) && Intrinsics.areEqual(this.thread, photosCommentXtrPid.thread);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.date * 31) + this.fromId) * 31) + this.id) * 31) + this.pid) * 31) + this.text.hashCode()) * 31;
        List<WallCommentAttachment> list = this.attachments;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        BaseLikesInfo baseLikesInfo = this.likes;
        int iHashCode3 = (iHashCode2 + (baseLikesInfo == null ? 0 : baseLikesInfo.hashCode())) * 31;
        Integer num = this.replyToComment;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.replyToUser;
        int iHashCode5 = (iHashCode4 + (num2 == null ? 0 : num2.hashCode())) * 31;
        List<Integer> list2 = this.parentsStack;
        int iHashCode6 = (iHashCode5 + (list2 == null ? 0 : list2.hashCode())) * 31;
        CommentThread commentThread = this.thread;
        return iHashCode6 + (commentThread != null ? commentThread.hashCode() : 0);
    }

    public String toString() {
        return "PhotosCommentXtrPid(date=" + this.date + ", fromId=" + this.fromId + ", id=" + this.id + ", pid=" + this.pid + ", text=" + this.text + ", attachments=" + this.attachments + ", likes=" + this.likes + ", replyToComment=" + this.replyToComment + ", replyToUser=" + this.replyToUser + ", parentsStack=" + this.parentsStack + ", thread=" + this.thread + ')';
    }

    public PhotosCommentXtrPid(int i, int i2, int i3, int i4, String text, List<WallCommentAttachment> list, BaseLikesInfo baseLikesInfo, Integer num, Integer num2, List<Integer> list2, CommentThread commentThread) {
        Intrinsics.checkNotNullParameter(text, "text");
        this.date = i;
        this.fromId = i2;
        this.id = i3;
        this.pid = i4;
        this.text = text;
        this.attachments = list;
        this.likes = baseLikesInfo;
        this.replyToComment = num;
        this.replyToUser = num2;
        this.parentsStack = list2;
        this.thread = commentThread;
    }

    public /* synthetic */ PhotosCommentXtrPid(int i, int i2, int i3, int i4, String str, List list, BaseLikesInfo baseLikesInfo, Integer num, Integer num2, List list2, CommentThread commentThread, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, i3, i4, str, (i5 & 32) != 0 ? null : list, (i5 & 64) != 0 ? null : baseLikesInfo, (i5 & 128) != 0 ? null : num, (i5 & 256) != 0 ? null : num2, (i5 & 512) != 0 ? null : list2, (i5 & 1024) != 0 ? null : commentThread);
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

    public final int getPid() {
        return this.pid;
    }

    public final String getText() {
        return this.text;
    }

    public final List<WallCommentAttachment> getAttachments() {
        return this.attachments;
    }

    public final BaseLikesInfo getLikes() {
        return this.likes;
    }

    public final Integer getReplyToComment() {
        return this.replyToComment;
    }

    public final Integer getReplyToUser() {
        return this.replyToUser;
    }

    public final List<Integer> getParentsStack() {
        return this.parentsStack;
    }

    public final CommentThread getThread() {
        return this.thread;
    }
}
