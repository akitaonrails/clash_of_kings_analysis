package com.vk.sdk.api.stories.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesStoryStats.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u001b\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001BE\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\u0006\u0010\n\u001a\u00020\u0003¢\u0006\u0002\u0010\u000bJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0018\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0019\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001a\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001b\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001c\u001a\u00020\u0003HÆ\u0003JY\u0010\u001d\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\b\b\u0002\u0010\n\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\u001e\u001a\u00020\u001f2\b\u0010 \u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010!\u001a\u00020\"HÖ\u0001J\t\u0010#\u001a\u00020$HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u0016\u0010\n\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\rR\u0016\u0010\u0005\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\rR\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\rR\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\rR\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\rR\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\r¨\u0006%"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesStoryStats;", "", "answer", "Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;", "bans", "openLink", "replies", "shares", "subscribers", "views", "likes", "(Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;)V", "getAnswer", "()Lcom/vk/sdk/api/stories/dto/StoriesStoryStatsStat;", "getBans", "getLikes", "getOpenLink", "getReplies", "getShares", "getSubscribers", "getViews", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesStoryStats {

    @SerializedName("answer")
    private final StoriesStoryStatsStat answer;

    @SerializedName("bans")
    private final StoriesStoryStatsStat bans;

    @SerializedName("likes")
    private final StoriesStoryStatsStat likes;

    @SerializedName("open_link")
    private final StoriesStoryStatsStat openLink;

    @SerializedName("replies")
    private final StoriesStoryStatsStat replies;

    @SerializedName("shares")
    private final StoriesStoryStatsStat shares;

    @SerializedName("subscribers")
    private final StoriesStoryStatsStat subscribers;

    @SerializedName("views")
    private final StoriesStoryStatsStat views;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final StoriesStoryStatsStat getAnswer() {
        return this.answer;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final StoriesStoryStatsStat getBans() {
        return this.bans;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final StoriesStoryStatsStat getOpenLink() {
        return this.openLink;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final StoriesStoryStatsStat getReplies() {
        return this.replies;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final StoriesStoryStatsStat getShares() {
        return this.shares;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final StoriesStoryStatsStat getSubscribers() {
        return this.subscribers;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final StoriesStoryStatsStat getViews() {
        return this.views;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final StoriesStoryStatsStat getLikes() {
        return this.likes;
    }

    public final StoriesStoryStats copy(StoriesStoryStatsStat answer, StoriesStoryStatsStat bans, StoriesStoryStatsStat openLink, StoriesStoryStatsStat replies, StoriesStoryStatsStat shares, StoriesStoryStatsStat subscribers, StoriesStoryStatsStat views, StoriesStoryStatsStat likes) {
        Intrinsics.checkNotNullParameter(answer, "answer");
        Intrinsics.checkNotNullParameter(bans, "bans");
        Intrinsics.checkNotNullParameter(openLink, "openLink");
        Intrinsics.checkNotNullParameter(replies, "replies");
        Intrinsics.checkNotNullParameter(shares, "shares");
        Intrinsics.checkNotNullParameter(subscribers, "subscribers");
        Intrinsics.checkNotNullParameter(views, "views");
        Intrinsics.checkNotNullParameter(likes, "likes");
        return new StoriesStoryStats(answer, bans, openLink, replies, shares, subscribers, views, likes);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesStoryStats)) {
            return false;
        }
        StoriesStoryStats storiesStoryStats = (StoriesStoryStats) other;
        return Intrinsics.areEqual(this.answer, storiesStoryStats.answer) && Intrinsics.areEqual(this.bans, storiesStoryStats.bans) && Intrinsics.areEqual(this.openLink, storiesStoryStats.openLink) && Intrinsics.areEqual(this.replies, storiesStoryStats.replies) && Intrinsics.areEqual(this.shares, storiesStoryStats.shares) && Intrinsics.areEqual(this.subscribers, storiesStoryStats.subscribers) && Intrinsics.areEqual(this.views, storiesStoryStats.views) && Intrinsics.areEqual(this.likes, storiesStoryStats.likes);
    }

    public int hashCode() {
        return (((((((((((((this.answer.hashCode() * 31) + this.bans.hashCode()) * 31) + this.openLink.hashCode()) * 31) + this.replies.hashCode()) * 31) + this.shares.hashCode()) * 31) + this.subscribers.hashCode()) * 31) + this.views.hashCode()) * 31) + this.likes.hashCode();
    }

    public String toString() {
        return "StoriesStoryStats(answer=" + this.answer + ", bans=" + this.bans + ", openLink=" + this.openLink + ", replies=" + this.replies + ", shares=" + this.shares + ", subscribers=" + this.subscribers + ", views=" + this.views + ", likes=" + this.likes + ')';
    }

    public StoriesStoryStats(StoriesStoryStatsStat answer, StoriesStoryStatsStat bans, StoriesStoryStatsStat openLink, StoriesStoryStatsStat replies, StoriesStoryStatsStat shares, StoriesStoryStatsStat subscribers, StoriesStoryStatsStat views, StoriesStoryStatsStat likes) {
        Intrinsics.checkNotNullParameter(answer, "answer");
        Intrinsics.checkNotNullParameter(bans, "bans");
        Intrinsics.checkNotNullParameter(openLink, "openLink");
        Intrinsics.checkNotNullParameter(replies, "replies");
        Intrinsics.checkNotNullParameter(shares, "shares");
        Intrinsics.checkNotNullParameter(subscribers, "subscribers");
        Intrinsics.checkNotNullParameter(views, "views");
        Intrinsics.checkNotNullParameter(likes, "likes");
        this.answer = answer;
        this.bans = bans;
        this.openLink = openLink;
        this.replies = replies;
        this.shares = shares;
        this.subscribers = subscribers;
        this.views = views;
        this.likes = likes;
    }

    public final StoriesStoryStatsStat getAnswer() {
        return this.answer;
    }

    public final StoriesStoryStatsStat getBans() {
        return this.bans;
    }

    public final StoriesStoryStatsStat getOpenLink() {
        return this.openLink;
    }

    public final StoriesStoryStatsStat getReplies() {
        return this.replies;
    }

    public final StoriesStoryStatsStat getShares() {
        return this.shares;
    }

    public final StoriesStoryStatsStat getSubscribers() {
        return this.subscribers;
    }

    public final StoriesStoryStatsStat getViews() {
        return this.views;
    }

    public final StoriesStoryStatsStat getLikes() {
        return this.likes;
    }
}
