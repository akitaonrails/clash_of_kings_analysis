package com.twitter.sdk.android.tweetui;

import com.twitter.sdk.android.core.Callback;
import com.twitter.sdk.android.core.Result;
import com.twitter.sdk.android.core.TwitterCore;
import com.twitter.sdk.android.core.TwitterException;
import com.twitter.sdk.android.core.models.Tweet;
import com.twitter.sdk.android.core.models.TweetBuilder;
import com.twitter.sdk.android.core.models.TwitterCollection;
import com.twitter.sdk.android.core.models.User;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import retrofit2.Call;

/* JADX INFO: loaded from: classes3.dex */
public class CollectionTimeline extends BaseTimeline implements Timeline<Tweet> {
    static final String COLLECTION_PREFIX = "custom-";
    private static final String SCRIBE_SECTION = "collection";
    final String collectionIdentifier;
    final Integer maxItemsPerRequest;
    final TwitterCore twitterCore;

    CollectionTimeline(TwitterCore twitterCore, Long l, Integer num) {
        if (l == null) {
            this.collectionIdentifier = null;
        } else {
            this.collectionIdentifier = COLLECTION_PREFIX + Long.toString(l.longValue());
        }
        this.twitterCore = twitterCore;
        this.maxItemsPerRequest = num;
    }

    @Override // com.twitter.sdk.android.tweetui.Timeline
    public void next(Long l, Callback<TimelineResult<Tweet>> callback) {
        createCollectionRequest(l, null).enqueue(new CollectionCallback(callback));
    }

    @Override // com.twitter.sdk.android.tweetui.Timeline
    public void previous(Long l, Callback<TimelineResult<Tweet>> callback) {
        createCollectionRequest(null, l).enqueue(new CollectionCallback(callback));
    }

    @Override // com.twitter.sdk.android.tweetui.BaseTimeline
    String getTimelineType() {
        return SCRIBE_SECTION;
    }

    Call<TwitterCollection> createCollectionRequest(Long l, Long l2) {
        return this.twitterCore.getApiClient().getCollectionService().collection(this.collectionIdentifier, this.maxItemsPerRequest, l2, l);
    }

    class CollectionCallback extends Callback<TwitterCollection> {
        final Callback<TimelineResult<Tweet>> cb;

        CollectionCallback(Callback<TimelineResult<Tweet>> callback) {
            this.cb = callback;
        }

        @Override // com.twitter.sdk.android.core.Callback
        public void success(Result<TwitterCollection> result) {
            TimelineResult timelineResult;
            TimelineCursor timelineCursor = CollectionTimeline.getTimelineCursor(result.data);
            List<Tweet> orderedTweets = CollectionTimeline.getOrderedTweets(result.data);
            if (timelineCursor != null) {
                timelineResult = new TimelineResult(timelineCursor, orderedTweets);
            } else {
                timelineResult = new TimelineResult(null, Collections.emptyList());
            }
            Callback<TimelineResult<Tweet>> callback = this.cb;
            if (callback != null) {
                callback.success(new Result<>(timelineResult, result.response));
            }
        }

        @Override // com.twitter.sdk.android.core.Callback
        public void failure(TwitterException twitterException) {
            Callback<TimelineResult<Tweet>> callback = this.cb;
            if (callback != null) {
                callback.failure(twitterException);
            }
        }
    }

    static List<Tweet> getOrderedTweets(TwitterCollection twitterCollection) {
        if (twitterCollection == null || twitterCollection.contents == null || twitterCollection.contents.tweetMap == null || twitterCollection.contents.userMap == null || twitterCollection.contents.tweetMap.isEmpty() || twitterCollection.contents.userMap.isEmpty() || twitterCollection.metadata == null || twitterCollection.metadata.timelineItems == null || twitterCollection.metadata.position == null) {
            return Collections.emptyList();
        }
        ArrayList arrayList = new ArrayList();
        Iterator<TwitterCollection.TimelineItem> it = twitterCollection.metadata.timelineItems.iterator();
        while (it.hasNext()) {
            arrayList.add(mapTweetToUsers(twitterCollection.contents.tweetMap.get(it.next().tweetItem.id), twitterCollection.contents.userMap));
        }
        return arrayList;
    }

    static Tweet mapTweetToUsers(Tweet tweet, Map<Long, User> map) {
        TweetBuilder user = new TweetBuilder().copy(tweet).setUser(map.get(Long.valueOf(tweet.user.id)));
        if (tweet.quotedStatus != null) {
            user.setQuotedStatus(mapTweetToUsers(tweet.quotedStatus, map));
        }
        return user.build();
    }

    static TimelineCursor getTimelineCursor(TwitterCollection twitterCollection) {
        if (twitterCollection == null || twitterCollection.metadata == null || twitterCollection.metadata.position == null) {
            return null;
        }
        return new TimelineCursor(twitterCollection.metadata.position.minPosition, twitterCollection.metadata.position.maxPosition);
    }

    public static class Builder {
        private Long collectionId;
        private Integer maxItemsPerRequest;
        private final TwitterCore twitterCore;

        public Builder() {
            this.maxItemsPerRequest = 30;
            this.twitterCore = TwitterCore.getInstance();
        }

        Builder(TwitterCore twitterCore) {
            this.maxItemsPerRequest = 30;
            this.twitterCore = twitterCore;
        }

        public Builder id(Long l) {
            this.collectionId = l;
            return this;
        }

        public Builder maxItemsPerRequest(Integer num) {
            this.maxItemsPerRequest = num;
            return this;
        }

        public CollectionTimeline build() {
            Long l = this.collectionId;
            if (l == null) {
                throw new IllegalStateException("collection id must not be null");
            }
            return new CollectionTimeline(this.twitterCore, l, this.maxItemsPerRequest);
        }
    }
}
