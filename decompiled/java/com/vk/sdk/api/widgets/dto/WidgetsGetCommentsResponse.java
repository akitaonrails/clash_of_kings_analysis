package com.vk.sdk.api.widgets.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WidgetsGetCommentsResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001b\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005¢\u0006\u0002\u0010\u0007J\t\u0010\f\u001a\u00020\u0003HÆ\u0003J\u000f\u0010\r\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0003J#\u0010\u000e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\u000e\b\u0002\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u0005HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001c\u0010\u0004\u001a\b\u0012\u0004\u0012\u00020\u00060\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/widgets/dto/WidgetsGetCommentsResponse;", "", "count", "", "posts", "", "Lcom/vk/sdk/api/widgets/dto/WidgetsWidgetComment;", "(ILjava/util/List;)V", "getCount", "()I", "getPosts", "()Ljava/util/List;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class WidgetsGetCommentsResponse {

    @SerializedName("count")
    private final int count;

    @SerializedName("posts")
    private final List<WidgetsWidgetComment> posts;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ WidgetsGetCommentsResponse copy$default(WidgetsGetCommentsResponse widgetsGetCommentsResponse, int i, List list, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = widgetsGetCommentsResponse.count;
        }
        if ((i2 & 2) != 0) {
            list = widgetsGetCommentsResponse.posts;
        }
        return widgetsGetCommentsResponse.copy(i, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getCount() {
        return this.count;
    }

    public final List<WidgetsWidgetComment> component2() {
        return this.posts;
    }

    public final WidgetsGetCommentsResponse copy(int count, List<WidgetsWidgetComment> posts) {
        Intrinsics.checkNotNullParameter(posts, "posts");
        return new WidgetsGetCommentsResponse(count, posts);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof WidgetsGetCommentsResponse)) {
            return false;
        }
        WidgetsGetCommentsResponse widgetsGetCommentsResponse = (WidgetsGetCommentsResponse) other;
        return this.count == widgetsGetCommentsResponse.count && Intrinsics.areEqual(this.posts, widgetsGetCommentsResponse.posts);
    }

    public int hashCode() {
        return (this.count * 31) + this.posts.hashCode();
    }

    public String toString() {
        return "WidgetsGetCommentsResponse(count=" + this.count + ", posts=" + this.posts + ')';
    }

    public WidgetsGetCommentsResponse(int i, List<WidgetsWidgetComment> posts) {
        Intrinsics.checkNotNullParameter(posts, "posts");
        this.count = i;
        this.posts = posts;
    }

    public final int getCount() {
        return this.count;
    }

    public final List<WidgetsWidgetComment> getPosts() {
        return this.posts;
    }
}
