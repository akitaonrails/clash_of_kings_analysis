package com.twitter.sdk.android.tweetui;

import com.twitter.sdk.android.core.Callback;
import com.twitter.sdk.android.core.Result;
import com.twitter.sdk.android.core.models.Tweet;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FixedTweetTimeline extends BaseTimeline implements Timeline<Tweet> {
    private static final String SCRIBE_SECTION = "fixed";
    final List<Tweet> tweets;

    FixedTweetTimeline(List<Tweet> list) {
        this.tweets = list == null ? new ArrayList<>() : list;
    }

    @Override // com.twitter.sdk.android.tweetui.Timeline
    public void next(Long l, Callback<TimelineResult<Tweet>> callback) {
        callback.success(new Result<>(new TimelineResult(new TimelineCursor(this.tweets), this.tweets), null));
    }

    @Override // com.twitter.sdk.android.tweetui.Timeline
    public void previous(Long l, Callback<TimelineResult<Tweet>> callback) {
        List listEmptyList = Collections.emptyList();
        callback.success(new Result<>(new TimelineResult(new TimelineCursor(listEmptyList), listEmptyList), null));
    }

    @Override // com.twitter.sdk.android.tweetui.BaseTimeline
    String getTimelineType() {
        return SCRIBE_SECTION;
    }

    public static class Builder {
        private List<Tweet> tweets;

        public Builder setTweets(List<Tweet> list) {
            this.tweets = list;
            return this;
        }

        public FixedTweetTimeline build() {
            return new FixedTweetTimeline(this.tweets);
        }
    }
}
