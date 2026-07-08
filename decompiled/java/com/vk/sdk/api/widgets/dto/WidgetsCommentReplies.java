package com.vk.sdk.api.widgets.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WidgetsCommentReplies.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B/\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007¢\u0006\u0002\u0010\tJ\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\rJ\u0011\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0003J8\u0010\u0014\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u0015J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u0005HÖ\u0001J\t\u0010\u001a\u001a\u00020\u001bHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u001e\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010¨\u0006\u001c"}, d2 = {"Lcom/vk/sdk/api/widgets/dto/WidgetsCommentReplies;", "", "canPost", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "count", "", "replies", "", "Lcom/vk/sdk/api/widgets/dto/WidgetsCommentRepliesItem;", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/util/List;)V", "getCanPost", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getReplies", "()Ljava/util/List;", "component1", "component2", "component3", "copy", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/sdk/api/widgets/dto/WidgetsCommentReplies;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WidgetsCommentReplies {

    @SerializedName("can_post")
    private final BaseBoolInt canPost;

    @SerializedName("count")
    private final Integer count;

    @SerializedName("replies")
    private final List<WidgetsCommentRepliesItem> replies;

    public WidgetsCommentReplies() {
        this(null, null, null, 7, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ WidgetsCommentReplies copy$default(WidgetsCommentReplies widgetsCommentReplies, BaseBoolInt baseBoolInt, Integer num, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = widgetsCommentReplies.canPost;
        }
        if ((i & 2) != 0) {
            num = widgetsCommentReplies.count;
        }
        if ((i & 4) != 0) {
            list = widgetsCommentReplies.replies;
        }
        return widgetsCommentReplies.copy(baseBoolInt, num, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getCanPost() {
        return this.canPost;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCount() {
        return this.count;
    }

    public final List<WidgetsCommentRepliesItem> component3() {
        return this.replies;
    }

    public final WidgetsCommentReplies copy(BaseBoolInt canPost, Integer count, List<WidgetsCommentRepliesItem> replies) {
        return new WidgetsCommentReplies(canPost, count, replies);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WidgetsCommentReplies)) {
            return false;
        }
        WidgetsCommentReplies widgetsCommentReplies = (WidgetsCommentReplies) other;
        return this.canPost == widgetsCommentReplies.canPost && Intrinsics.areEqual(this.count, widgetsCommentReplies.count) && Intrinsics.areEqual(this.replies, widgetsCommentReplies.replies);
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.canPost;
        int iHashCode = (baseBoolInt == null ? 0 : baseBoolInt.hashCode()) * 31;
        Integer num = this.count;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        List<WidgetsCommentRepliesItem> list = this.replies;
        return iHashCode2 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "WidgetsCommentReplies(canPost=" + this.canPost + ", count=" + this.count + ", replies=" + this.replies + ')';
    }

    public WidgetsCommentReplies(BaseBoolInt baseBoolInt, Integer num, List<WidgetsCommentRepliesItem> list) {
        this.canPost = baseBoolInt;
        this.count = num;
        this.replies = list;
    }

    public /* synthetic */ WidgetsCommentReplies(BaseBoolInt baseBoolInt, Integer num, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : list);
    }

    public final BaseBoolInt getCanPost() {
        return this.canPost;
    }

    public final Integer getCount() {
        return this.count;
    }

    public final List<WidgetsCommentRepliesItem> getReplies() {
        return this.replies;
    }
}
