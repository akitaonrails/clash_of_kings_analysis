package com.vk.sdk.api.stats.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StatsActivity.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0017\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BM\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\tJ\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJV\u0010\u0018\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0019J\u0013\u0010\u001a\u001a\u00020\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001d\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001e\u001a\u00020\u001fHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\r\u0010\u000bR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u000e\u0010\u000bR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u000f\u0010\u000bR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u0010\u0010\u000bR\u001a\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\u0011\u0010\u000b¨\u0006 "}, d2 = {"Lcom/vk/sdk/api/stats/dto/StatsActivity;", "", "comments", "", "copies", "hidden", "likes", "subscribed", "unsubscribed", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getComments", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCopies", "getHidden", "getLikes", "getSubscribed", "getUnsubscribed", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/stats/dto/StatsActivity;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StatsActivity {

    @SerializedName("comments")
    private final Integer comments;

    @SerializedName("copies")
    private final Integer copies;

    @SerializedName("hidden")
    private final Integer hidden;

    @SerializedName("likes")
    private final Integer likes;

    @SerializedName("subscribed")
    private final Integer subscribed;

    @SerializedName("unsubscribed")
    private final Integer unsubscribed;

    public StatsActivity() {
        this(null, null, null, null, null, null, 63, null);
    }

    public static /* synthetic */ StatsActivity copy$default(StatsActivity statsActivity, Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, int i, Object obj) {
        if ((i & 1) != 0) {
            num = statsActivity.comments;
        }
        if ((i & 2) != 0) {
            num2 = statsActivity.copies;
        }
        Integer num7 = num2;
        if ((i & 4) != 0) {
            num3 = statsActivity.hidden;
        }
        Integer num8 = num3;
        if ((i & 8) != 0) {
            num4 = statsActivity.likes;
        }
        Integer num9 = num4;
        if ((i & 16) != 0) {
            num5 = statsActivity.subscribed;
        }
        Integer num10 = num5;
        if ((i & 32) != 0) {
            num6 = statsActivity.unsubscribed;
        }
        return statsActivity.copy(num, num7, num8, num9, num10, num6);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getComments() {
        return this.comments;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCopies() {
        return this.copies;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getHidden() {
        return this.hidden;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getLikes() {
        return this.likes;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getSubscribed() {
        return this.subscribed;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getUnsubscribed() {
        return this.unsubscribed;
    }

    public final StatsActivity copy(Integer comments, Integer copies, Integer hidden, Integer likes, Integer subscribed, Integer unsubscribed) {
        return new StatsActivity(comments, copies, hidden, likes, subscribed, unsubscribed);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StatsActivity)) {
            return false;
        }
        StatsActivity statsActivity = (StatsActivity) other;
        return Intrinsics.areEqual(this.comments, statsActivity.comments) && Intrinsics.areEqual(this.copies, statsActivity.copies) && Intrinsics.areEqual(this.hidden, statsActivity.hidden) && Intrinsics.areEqual(this.likes, statsActivity.likes) && Intrinsics.areEqual(this.subscribed, statsActivity.subscribed) && Intrinsics.areEqual(this.unsubscribed, statsActivity.unsubscribed);
    }

    public int hashCode() {
        Integer num = this.comments;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.copies;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.hidden;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.likes;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Integer num5 = this.subscribed;
        int iHashCode5 = (iHashCode4 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.unsubscribed;
        return iHashCode5 + (num6 != null ? num6.hashCode() : 0);
    }

    public String toString() {
        return "StatsActivity(comments=" + this.comments + ", copies=" + this.copies + ", hidden=" + this.hidden + ", likes=" + this.likes + ", subscribed=" + this.subscribed + ", unsubscribed=" + this.unsubscribed + ')';
    }

    public StatsActivity(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6) {
        this.comments = num;
        this.copies = num2;
        this.hidden = num3;
        this.likes = num4;
        this.subscribed = num5;
        this.unsubscribed = num6;
    }

    public /* synthetic */ StatsActivity(Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : num5, (i & 32) != 0 ? null : num6);
    }

    public final Integer getComments() {
        return this.comments;
    }

    public final Integer getCopies() {
        return this.copies;
    }

    public final Integer getHidden() {
        return this.hidden;
    }

    public final Integer getLikes() {
        return this.likes;
    }

    public final Integer getSubscribed() {
        return this.subscribed;
    }

    public final Integer getUnsubscribed() {
        return this.unsubscribed;
    }
}
