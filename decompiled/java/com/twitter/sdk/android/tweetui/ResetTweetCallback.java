package com.twitter.sdk.android.tweetui;

import com.twitter.sdk.android.core.Callback;
import com.twitter.sdk.android.core.Result;
import com.twitter.sdk.android.core.TwitterException;
import com.twitter.sdk.android.core.models.Tweet;

/* JADX INFO: loaded from: classes3.dex */
class ResetTweetCallback extends Callback<Tweet> {
    final BaseTweetView baseTweetView;
    final Callback<Tweet> cb;
    final TweetRepository tweetRepository;

    ResetTweetCallback(BaseTweetView baseTweetView, TweetRepository tweetRepository, Callback<Tweet> callback) {
        this.baseTweetView = baseTweetView;
        this.tweetRepository = tweetRepository;
        this.cb = callback;
    }

    @Override // com.twitter.sdk.android.core.Callback
    public void success(Result<Tweet> result) {
        this.tweetRepository.updateCache(result.data);
        this.baseTweetView.setTweet(result.data);
        Callback<Tweet> callback = this.cb;
        if (callback != null) {
            callback.success(result);
        }
    }

    @Override // com.twitter.sdk.android.core.Callback
    public void failure(TwitterException twitterException) {
        Callback<Tweet> callback = this.cb;
        if (callback != null) {
            callback.failure(twitterException);
        }
    }
}
