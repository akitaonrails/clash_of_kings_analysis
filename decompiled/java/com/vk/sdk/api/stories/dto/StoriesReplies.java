package com.vk.sdk.api.stories.dto;

import com.elex.chatservice.util.LogUtil;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesReplies.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0019\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0005J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ$\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u000eJ\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\t¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesReplies;", "", "count", "", "new", "(ILjava/lang/Integer;)V", "getCount", "()I", LogUtil.CHAT_CONNECT_GET_NEW, "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "component1", "component2", "copy", "(ILjava/lang/Integer;)Lcom/vk/sdk/api/stories/dto/StoriesReplies;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesReplies {

    @SerializedName("count")
    private final int count;

    @SerializedName("new")
    private final Integer new;

    public static /* synthetic */ StoriesReplies copy$default(StoriesReplies storiesReplies, int i, Integer num, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = storiesReplies.count;
        }
        if ((i2 & 2) != 0) {
            num = storiesReplies.new;
        }
        return storiesReplies.copy(i, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getNew() {
        return this.new;
    }

    public final StoriesReplies copy(int count, Integer num) {
        return new StoriesReplies(count, num);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesReplies)) {
            return false;
        }
        StoriesReplies storiesReplies = (StoriesReplies) other;
        return this.count == storiesReplies.count && Intrinsics.areEqual(this.new, storiesReplies.new);
    }

    public int hashCode() {
        int i = this.count * 31;
        Integer num = this.new;
        return i + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "StoriesReplies(count=" + this.count + ", new=" + this.new + ')';
    }

    public StoriesReplies(int i, Integer num) {
        this.count = i;
        this.new = num;
    }

    public /* synthetic */ StoriesReplies(int i, Integer num, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : num);
    }

    public final int getCount() {
        return this.count;
    }

    public final Integer getNew() {
        return this.new;
    }
}
