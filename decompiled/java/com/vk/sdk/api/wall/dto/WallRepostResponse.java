package com.vk.sdk.api.wall.dto;

import com.facebook.share.internal.ShareConstants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WallRepostResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0018\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B=\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\tJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\rJN\u0010\u0019\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u001aJ\u0013\u0010\u001b\u001a\u00020\u001c2\b\u0010\u001d\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001e\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001f\u001a\u00020 HÖ\u0001R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000bR\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u000bR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0012\u0010\r¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallRepostResponse;", "", "success", "", ShareConstants.RESULT_POST_ID, "repostsCount", "likesCount", "wallRepostCount", "mailRepostCount", "(IIIILjava/lang/Integer;Ljava/lang/Integer;)V", "getLikesCount", "()I", "getMailRepostCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getPostId", "getRepostsCount", "getSuccess", "getWallRepostCount", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(IIIILjava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/wall/dto/WallRepostResponse;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WallRepostResponse {

    @SerializedName("likes_count")
    private final int likesCount;

    @SerializedName("mail_repost_count")
    private final Integer mailRepostCount;

    @SerializedName(ShareConstants.WEB_DIALOG_RESULT_PARAM_POST_ID)
    private final int postId;

    @SerializedName("reposts_count")
    private final int repostsCount;

    @SerializedName("success")
    private final int success;

    @SerializedName("wall_repost_count")
    private final Integer wallRepostCount;

    public static /* synthetic */ WallRepostResponse copy$default(WallRepostResponse wallRepostResponse, int i, int i2, int i3, int i4, Integer num, Integer num2, int i5, Object obj) {
        if ((i5 & 1) != 0) {
            i = wallRepostResponse.success;
        }
        if ((i5 & 2) != 0) {
            i2 = wallRepostResponse.postId;
        }
        int i6 = i2;
        if ((i5 & 4) != 0) {
            i3 = wallRepostResponse.repostsCount;
        }
        int i7 = i3;
        if ((i5 & 8) != 0) {
            i4 = wallRepostResponse.likesCount;
        }
        int i8 = i4;
        if ((i5 & 16) != 0) {
            num = wallRepostResponse.wallRepostCount;
        }
        Integer num3 = num;
        if ((i5 & 32) != 0) {
            num2 = wallRepostResponse.mailRepostCount;
        }
        return wallRepostResponse.copy(i, i6, i7, i8, num3, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getSuccess() {
        return this.success;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getPostId() {
        return this.postId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getRepostsCount() {
        return this.repostsCount;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getLikesCount() {
        return this.likesCount;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getWallRepostCount() {
        return this.wallRepostCount;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getMailRepostCount() {
        return this.mailRepostCount;
    }

    public final WallRepostResponse copy(int success, int postId, int repostsCount, int likesCount, Integer wallRepostCount, Integer mailRepostCount) {
        return new WallRepostResponse(success, postId, repostsCount, likesCount, wallRepostCount, mailRepostCount);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WallRepostResponse)) {
            return false;
        }
        WallRepostResponse wallRepostResponse = (WallRepostResponse) other;
        return this.success == wallRepostResponse.success && this.postId == wallRepostResponse.postId && this.repostsCount == wallRepostResponse.repostsCount && this.likesCount == wallRepostResponse.likesCount && Intrinsics.areEqual(this.wallRepostCount, wallRepostResponse.wallRepostCount) && Intrinsics.areEqual(this.mailRepostCount, wallRepostResponse.mailRepostCount);
    }

    public int hashCode() {
        int i = ((((((this.success * 31) + this.postId) * 31) + this.repostsCount) * 31) + this.likesCount) * 31;
        Integer num = this.wallRepostCount;
        int iHashCode = (i + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.mailRepostCount;
        return iHashCode + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "WallRepostResponse(success=" + this.success + ", postId=" + this.postId + ", repostsCount=" + this.repostsCount + ", likesCount=" + this.likesCount + ", wallRepostCount=" + this.wallRepostCount + ", mailRepostCount=" + this.mailRepostCount + ')';
    }

    public WallRepostResponse(int i, int i2, int i3, int i4, Integer num, Integer num2) {
        this.success = i;
        this.postId = i2;
        this.repostsCount = i3;
        this.likesCount = i4;
        this.wallRepostCount = num;
        this.mailRepostCount = num2;
    }

    public /* synthetic */ WallRepostResponse(int i, int i2, int i3, int i4, Integer num, Integer num2, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, i3, i4, (i5 & 16) != 0 ? null : num, (i5 & 32) != 0 ? null : num2);
    }

    public final int getSuccess() {
        return this.success;
    }

    public final int getPostId() {
        return this.postId;
    }

    public final int getRepostsCount() {
        return this.repostsCount;
    }

    public final int getLikesCount() {
        return this.likesCount;
    }

    public final Integer getWallRepostCount() {
        return this.wallRepostCount;
    }

    public final Integer getMailRepostCount() {
        return this.mailRepostCount;
    }
}
