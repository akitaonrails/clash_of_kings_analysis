package com.twitter.sdk.android.tweetui;

import com.twitter.sdk.android.core.internal.scribe.ScribeItem;

/* JADX INFO: loaded from: classes3.dex */
public interface VideoScribeClient {
    void impression(ScribeItem scribeItem);

    void play(ScribeItem scribeItem);
}
