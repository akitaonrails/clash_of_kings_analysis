package com.twitter.sdk.android.tweetui;

import com.twitter.sdk.android.core.Callback;
import com.twitter.sdk.android.core.models.Tweet;

/* JADX INFO: loaded from: classes3.dex */
class BaseTweetAction {
    protected final Callback<Tweet> actionCallback;

    BaseTweetAction(Callback<Tweet> callback) {
        this.actionCallback = callback;
    }

    Callback<Tweet> getActionCallback() {
        return this.actionCallback;
    }
}
